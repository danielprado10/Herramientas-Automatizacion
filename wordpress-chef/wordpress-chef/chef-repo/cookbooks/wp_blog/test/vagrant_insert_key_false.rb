Vagrant.configure("2") do |config|
  config.ssh.insert_key = false

    # Forzar que el NAT de VirtualBox resuelva DNS a traves del host
  config.vm.provider "virtualbox" do |vb|
    vb.customize ["modifyvm", :id, "--natdnshostresolver1", "on"]
    vb.customize ["modifyvm", :id, "--natdnsproxy1", "on"]
  end
 
  config.vm.network "forwarded_port",
    guest: 80,
    host: 8080,
    auto_correct: true
end
