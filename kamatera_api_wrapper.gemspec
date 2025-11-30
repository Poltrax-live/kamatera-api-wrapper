# frozen_string_literal: true
lib = File.expand_path('../lib', __FILE__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require 'kamatera_api_wrapper'

Gem::Specification.new do |spec|
  spec.name          = "kamatera_api_wrapper"
  spec.version       = KamateraApiWrapper::VERSION
  spec.authors       = ["Stanislaw Zawadzki"]
  spec.email         = ["st.zawadzki@gmail.com"]

  spec.summary       = "Simple Ruby wrapper for Kamatera server API"
  spec.description   = "A small client for authenticating with Kamatera and calling server endpoints (GET /servers, etc.)"
  spec.homepage      = ""
  spec.license       = "MIT"

  spec.files         = Dir.chdir(File.expand_path(__dir__)) do
    `git ls-files -z`.split("\x0")
  end
  spec.require_paths = ["lib"]

  spec.add_development_dependency "bundler"
  spec.add_development_dependency "rake"
  spec.add_development_dependency "rspec"
  spec.add_development_dependency "webmock"

  spec.add_runtime_dependency "faraday", "~> 2.0"
  spec.add_runtime_dependency "faraday-retry"
  spec.add_runtime_dependency "multi_json", "~> 1.15"
end
