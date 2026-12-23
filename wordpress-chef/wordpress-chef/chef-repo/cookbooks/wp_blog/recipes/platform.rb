# Define atributos de plataforma para que las recetas sean
# reutilizables en Debian/Ubuntu y RHEL/Rocky.

if platform_family?('rhel')
  node.run_state['web_pkg']     = 'httpd'
  node.run_state['web_service'] = 'httpd'
  node.run_state['db_pkg']      = 'mariadb-server'
  node.run_state['db_service']  = 'mariadb'
  node.run_state['php_pkgs']    = %w(php php-mysqlnd php-cli curl unzip rsync)
  node.run_state['web_user']    = 'apache'
else
  node.run_state['web_pkg']     = 'apache2'
  node.run_state['web_service'] = 'apache2'
  node.run_state['db_pkg']      = 'mysql-server'
  node.run_state['db_service']  = 'mysql'
  node.run_state['php_pkgs']    = %w(php php-mysql libapache2-mod-php php-cli curl unzip rsync)
  node.run_state['web_user']    = 'www-data'
end

node.run_state['docroot'] = '/var/www/html'