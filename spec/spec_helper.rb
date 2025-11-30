require "bundler/setup"
require "kamatera_api_wrapper"
require "webmock/rspec"

RSpec.configure do |config|
  config.order = :random
  config.example_status_persistence_file_path = ".rspec_status"
end
