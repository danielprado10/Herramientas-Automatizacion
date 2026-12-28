# =========================================================
# Receta: servidor web (Apache) + PHP
# Reutilizable en Ubuntu/Debian (apache2) y RHEL/Rocky (httpd).
# =========================================================

include_recipe 'wp_blog::platform'

web_pkg     = node.run_state['web_pkg']     || (platform_family?('rhel') ? 'httpd' : 'apache2')
web_service = node.run_state['web_service'] || (platform_family?('rhel') ? 'httpd' : 'apache2')
php_pkgs    = node.run_state['php_pkgs']    || (platform_family?('rhel') ? %w(php php-mysqlnd php-cli php-json curl unzip rsync) : %w(php php-mysql libapache2-mod-php php-cli curl unzip rsync))
docroot     = node.run_state['docroot']     || '/var/www/html'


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

apt_update 'update' do
  action :update
  only_if { platform_family?('debian') }
end

package web_pkg do
  action :install
end

execute 'enable_php_74_module' do
  command 'dnf -y module reset php && dnf -y module enable php:7.4 && dnf -y clean all && dnf -y makecache'
  only_if { platform_family?('rhel') }
end

package php_pkgs do
  action :install
  flush_cache [:before]
end

package 'php-json' do
  action :install
  flush_cache [:before]
  only_if { platform_family?('rhel') }
end


service web_service do
  action [:enable, :start]
end

file "#{docroot}/index.html" do
  content "<h1>Apache OK - provisionado por Chef</h1>
"
  action :create
  only_if { !::File.exist?("#{docroot}/wp-settings.php") }
end

file "#{docroot}/index.html" do
  action :delete
  only_if { ::File.exist?("#{docroot}/wp-settings.php") }
end
