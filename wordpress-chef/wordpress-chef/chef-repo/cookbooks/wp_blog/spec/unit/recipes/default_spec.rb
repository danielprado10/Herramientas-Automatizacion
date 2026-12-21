require_relative "../../spec_helper"

describe "wp_blog::default" do
  before do
    stub_command("/usr/local/bin/wp core is-installed --path=/var/www/html --allow-root").and_return(false)
  end

  let(:chef_run) do
    ChefSpec::SoloRunner.new(platform: "ubuntu", version: "20.04").converge(described_recipe)
  end

  it "instala apache2" do
    expect(chef_run).to install_package("apache2")
  end

  it "instala php y módulos necesarios" do
    pkgs = %w(php php-mysql libapache2-mod-php php-cli curl unzip rsync)

    installed = chef_run.run_context.resource_collection.all_resources.select do |r|
      [:package, :apt_package].include?(r.resource_name) && Array(r.action).include?(:install)
    end

    installed_pkgs = installed.flat_map do |r|
      Array(r.respond_to?(:package_name) ? r.package_name : r.name)
    end.map(&:to_s)

    pkgs.each { |p| expect(installed_pkgs).to include(p) }
  end

  it "instala mysql-server" do
    expect(chef_run).to install_package("mysql-server")
  end

  it "habilita apache2" do
    expect(chef_run).to enable_service("apache2")
  end

  it "arranca apache2" do
    expect(chef_run).to start_service("apache2")
  end

  it "habilita mysql" do
    expect(chef_run).to enable_service("mysql")
  end

  it "arranca mysql" do
    expect(chef_run).to start_service("mysql")
  end

  it "crea la base de datos de WordPress" do
    expect(chef_run).to run_execute("create_wordpress_db")
  end

  it "crea el usuario de WordPress" do
    expect(chef_run).to run_execute("create_wordpress_user")
  end

  it "concede privilegios al usuario de WordPress" do
    expect(chef_run).to run_execute("grant_wordpress_privileges")
  end

  it "descarga el paquete de WordPress" do
    expect(chef_run).to create_remote_file("/tmp/wordpress.zip")
  end

  it "crea el archivo wp-config.php" do
    expect(chef_run).to run_bash("create_wp_config")
  end

  it "descarga WP-CLI" do
    expect(chef_run).to create_remote_file("/usr/local/bin/wp")
  end

  it "ejecuta la instalación de WordPress con WP-CLI" do
    expect(chef_run).to run_bash("wp_core_install")
  end
end
