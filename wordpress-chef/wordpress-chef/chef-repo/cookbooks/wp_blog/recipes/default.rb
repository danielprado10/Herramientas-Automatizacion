
file '/root/.rnd' do
  owner 'root'
  group 'root'
  mode '0600'
  action :create_if_missing
end

ruby_block 'set openssl RANDFILE' do
  block do
    ENV['RANDFILE'] = '/root/.rnd'
  end
  action :run
end


# 1) Actualizar apt (solo Ubuntu/Debian)
apt_update 'update' do
  action :update
  only_if { platform_family?('debian') }
end

# 2) Instalar paquetes
package 'apache2' do
  action :install
end

package %w(php php-mysql libapache2-mod-php php-cli curl unzip) do
  action :install
end

package 'mysql-server' do
  action :install
end

# 3) Levantar servicios (habilitar al arranque)
service 'apache2' do
  action [:enable, :start]
end

service 'mysql' do
  action [:enable, :start]
end

# 4) Página de prueba para confirmar que Apache sirve contenido
file '/var/www/html/index.html' do
  content "<h1>Apache OK - provisionado por Chef</h1>\n"
  action :create
  only_if { !::File.exist?('/var/www/html/wp-settings.php') }
end

# Si ya hay WordPress, eliminamos index.html para que cargue index.php
file '/var/www/html/index.html' do
  action :delete
  only_if { ::File.exist?('/var/www/html/wp-settings.php') }
end


# Paso 5: WordPress
# =========================

db_name = 'wordpress'
db_user = 'wp_user'
db_pass = 'WpPass123*'   # para actividad; en real usar vault/secrets

# 1) Crear BD y usuario (idempotente)
execute 'create_wordpress_db' do
  command "mysql -uroot -e \"CREATE DATABASE IF NOT EXISTS #{db_name} DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;\""
end

execute 'create_wordpress_user' do
  command "mysql -uroot -e \"CREATE USER IF NOT EXISTS '#{db_user}'@'localhost' IDENTIFIED BY '#{db_pass}';\""
end

execute 'grant_wordpress_privileges' do
  command "mysql -uroot -e \"GRANT ALL PRIVILEGES ON #{db_name}.* TO '#{db_user}'@'localhost'; FLUSH PRIVILEGES;\""
end

# 2) Descargar WordPress (última versión) como zip
remote_file '/tmp/wordpress.zip' do
  source 'https://wordpress.org/latest.zip'
  action :create
end

# 3) Descomprimir WordPress solo si no existe
bash 'extract_wordpress' do
  cwd '/tmp'
  code <<-EOH
    rm -rf /tmp/wordpress
    unzip -o /tmp/wordpress.zip -d /tmp
  EOH
  not_if { ::File.exist?('/tmp/wordpress/wp-settings.php') }
end

# 4) Copiar WordPress a /var/www/html solo si no está ya instalado
bash 'deploy_wordpress' do
  code <<-EOH
    rsync -a /tmp/wordpress/ /var/www/html/
  EOH
  not_if { ::File.exist?('/var/www/html/wp-settings.php') }
end

# 5) Crear wp-config.php (si no existe)
bash 'create_wp_config' do
  cwd '/var/www/html'
  code <<-EOH
    cp -n wp-config-sample.php wp-config.php
    sed -i "s/database_name_here/#{db_name}/" wp-config.php
    sed -i "s/username_here/#{db_user}/" wp-config.php
    sed -i "s/password_here/#{db_pass}/" wp-config.php
  EOH
  not_if { ::File.exist?('/var/www/html/wp-config.php') }
end

# 6) Permisos para Apache
execute 'set_permissions' do
  command "chown -R www-data:www-data /var/www/html && find /var/www/html -type d -exec chmod 755 {} \\; && find /var/www/html -type f -exec chmod 644 {} \\;"
end

# 7) Reiniciar Apache para asegurar carga de PHP/WP
service 'apache2' do
  action :restart
end

# =========================
# Paso 6: Instalación automática con WP-CLI
# =========================

remote_file '/usr/local/bin/wp' do
  source 'https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar'
  mode '0755'
  action :create
end

execute 'wp_cli_info' do
  command 'php /usr/local/bin/wp --info'
end

site_url   = 'http://192.168.33.50'
site_title = 'WordPress con Chef'
admin_user = 'admin'
admin_pass = 'Admin123*Chef'
admin_email = 'admin@example.com'

bash 'wp_core_install' do
  cwd '/var/www/html'
  code <<-EOH
    /usr/local/bin/wp core install \
      --path=/var/www/html \
      --url="#{site_url}" \
      --title="#{site_title}" \
      --admin_user="#{admin_user}" \
      --admin_password="#{admin_pass}" \
      --admin_email="#{admin_email}" \
      --skip-email \
      --allow-root
  EOH

  # Idempotencia real: solo saltar si WP ya está instalado en la BD
  not_if "/usr/local/bin/wp core is-installed --path=/var/www/html --allow-root"
end
