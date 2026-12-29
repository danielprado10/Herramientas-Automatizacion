# Despliegue de WordPress + instalacion automatica con WP-CLI

include_recipe 'wp_blog::platform'

web_service = node.run_state['web_service'] || (platform_family?('rhel') ? 'httpd' : 'apache2')
web_user    = node.run_state['web_user']    || (platform_family?('rhel') ? 'apache' : 'www-data')
docroot     = node.run_state['docroot']     || '/var/www/html'


db_name = 'wordpress'
db_user = 'wp_user'
db_pass = 'WpPass123*'

remote_file '/tmp/wordpress.zip' do
  source 'https://wordpress.org/latest.zip'
  action :create
  not_if { ::File.exist?("#{docroot}/wp-settings.php") }
end

bash 'extract_wordpress' do
  cwd '/tmp'
  code <<-EOH
    rm -rf /tmp/wordpress
    unzip -o /tmp/wordpress.zip -d /tmp
  EOH
  not_if { ::File.exist?('/tmp/wordpress/wp-settings.php') }
end

bash 'deploy_wordpress' do
  code <<-EOH
    rsync -a /tmp/wordpress/ #{docroot}/
  EOH
  not_if { ::File.exist?("#{docroot}/wp-settings.php") }
end

bash 'create_wp_config' do
  cwd docroot
  code <<-EOH
    cp -n wp-config-sample.php wp-config.php
    sed -i "s/database_name_here/#{db_name}/" wp-config.php
    sed -i "s/username_here/#{db_user}/" wp-config.php
    sed -i "s/password_here/#{db_pass}/" wp-config.php
  EOH
  not_if { ::File.exist?("#{docroot}/wp-config.php") }
end

execute 'set_permissions' do
  command "chown -R #{web_user}:#{web_user} #{docroot} && find #{docroot} -type d -exec chmod 755 {} \\; && find #{docroot} -type f -exec chmod 644 {} \\;"
end

service web_service do
  action :restart
end

remote_file '/usr/local/bin/wp' do
  source 'https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar'
  mode '0755'
  action :create
end

execute 'wp_cli_info' do
  command 'php /usr/local/bin/wp --info'
end

site_url    = 'http://192.168.33.50'
site_title  = 'WordPress con Chef'
admin_user  = 'admin'
admin_pass  = 'Admin123*Chef'
admin_email = 'admin@example.com'

bash 'wp_core_install' do
  cwd docroot
  code <<-EOH
    /usr/local/bin/wp core install \
      --path=#{docroot} \
      --url="#{site_url}" \
      --title="#{site_title}" \
      --admin_user="#{admin_user}" \
      --admin_password="#{admin_pass}" \
      --admin_email="#{admin_email}" \
      --skip-email \
      --allow-root
  EOH
  not_if "/usr/local/bin/wp core is-installed --path=#{docroot} --allow-root"
end
# Eliminar la pagina de prueba para que Apache sirva WordPress (index.php)
file "#{docroot}/index.html" do
  action :delete
  only_if { ::File.exist?("#{docroot}/wp-settings.php") }
end
