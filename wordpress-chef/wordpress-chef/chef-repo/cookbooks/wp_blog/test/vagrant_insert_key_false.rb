Vagrant.configure("2") do |config|
  config.ssh.insert_key = false

 
  config.vm.network "forwarded_port",
    guest: 80,
    host: 8080,
    auto_correct: true
end
