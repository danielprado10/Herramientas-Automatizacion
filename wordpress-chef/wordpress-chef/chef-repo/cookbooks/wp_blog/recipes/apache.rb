# Servidor web (Apache/httpd) + PHP

include_recipe 'wp_blog::platform'

web_pkg     = node.run_state['web_pkg']
web_service = node.run_state['web_service']
php_pkgs    = node.run_state['php_pkgs']
docroot     = node.run_state['docroot']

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

package php_pkgs do
  action :install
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
