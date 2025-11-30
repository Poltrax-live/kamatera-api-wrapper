require "faraday"
require 'faraday/retry'
require "multi_json"

require_relative "kamatera_api_wrapper/version"
require_relative "kamatera_api_wrapper/errors"
require_relative "kamatera_api_wrapper/client"

module KamateraApiWrapper
  class Error < StandardError; end
end
