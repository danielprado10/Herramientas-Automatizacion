require 'chefspec'
require 'chefspec/policyfile'

RSpec.configure do |config|
  config.before(:each) do
    stub_command("/usr/local/bin/wp core is-installed --path=/var/www/html --allow-root").and_return(false)
  end
end

