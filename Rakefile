require "rake/testtask"
require "rspec/core/rake_task"
require "kamatera_api_wrapper"

RSpec::Core::RakeTask.new(:spec)

GEMSPEC = Dir.glob("*.gemspec").first or raise "No gemspec found"

def gemspec_spec
  Gem::Specification.load(GEMSPEC)
end

desc "Build the gem into the pkg directory"
task :build do
  sh "rm -rf pkg"
  sh "mkdir -p pkg"
  sh "gem build #{GEMSPEC}"
  #sh "mv #{gem_filename} pkg/#{gem_filename}"
  #puts "Built: pkg/#{gem_filename}"
end

desc "Install the built gem locally"
task :install_local => :build do
  gem_filename = Dir.glob("pkg/*.gem").first or raise "No gem in pkg/"
  sh "gem install --local #{gem_filename}"
end

task default: :spec
