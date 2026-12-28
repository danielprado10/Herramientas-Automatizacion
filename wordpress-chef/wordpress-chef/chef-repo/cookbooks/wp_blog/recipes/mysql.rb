# Base de datos (MySQL/MariaDB) + BD y usuario de WordPress

include_recipe 'wp_blog::platform'

db_pkg     = node.run_state['db_pkg']     || (platform_family?('rhel') ? 'mariadb-server' : 'mysql-server')
db_service = node.run_state['db_service'] || (platform_family?('rhel') ? 'mariadb' : 'mysql')


db_name = 'wordpress'
db_user = 'wp_user'
db_pass = 'WpPass123*'

package db_pkg do
  action :install
end

service db_service do
  action [:enable, :start]
end

execute 'create_wordpress_db' do
  command "mysql -uroot -e \"CREATE DATABASE IF NOT EXISTS #{db_name} DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;\""
end

execute 'create_wordpress_user' do
  command "mysql -uroot -e \"CREATE USER IF NOT EXISTS '#{db_user}'@'localhost' IDENTIFIED BY '#{db_pass}';\""
end

execute 'grant_wordpress_privileges' do
  command "mysql -uroot -e \"GRANT ALL PRIVILEGES ON #{db_name}.* TO '#{db_user}'@'localhost'; FLUSH PRIVILEGES;\""
end
