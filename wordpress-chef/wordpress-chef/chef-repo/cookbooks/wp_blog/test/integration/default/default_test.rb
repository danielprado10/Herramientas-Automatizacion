# Pruebas de integracion (InSpec) - multiplataforma (Ubuntu y Rocky/RHEL)

web_service = os.redhat? ? 'httpd' : 'apache2'
db_service  = os.redhat? ? 'mariadb' : 'mysql'

control 'wp-1-servicios' do
  title 'Servidor web y base de datos activos'
  describe service(web_service) do
    it { should be_enabled }
    it { should be_running }
  end
  describe service(db_service) do
    it { should be_enabled }
    it { should be_running }
  end
end

control 'wp-2-puerto' do
  title 'El servidor web escucha en el puerto 80'
  describe port(80) do
    it { should be_listening }
  end
end

control 'wp-3-archivos-wp' do
  title 'WordPress desplegado y configurado'
  describe file('/var/www/html/wp-settings.php') do
    it { should exist }
  end
  describe file('/var/www/html/wp-config.php') do
    it { should exist }
    its('content') { should match(/wordpress/) }
  end
end

control 'wp-4-http' do
  title 'El sitio WordPress responde por HTTP'
  describe http('http://localhost') do
    its('status') { should cmp 200 }
  end
end

control 'wp-5-wp-instalado' do
  title 'WordPress instalado correctamente via WP-CLI'
  describe command('/usr/local/bin/wp core is-installed --path=/var/www/html --allow-root') do
    its('exit_status') { should eq 0 }
  end
end
