# frozen_string_literal: true

module KamateraApiWrapper
  module Errors
    class KamateraError < StandardError; end
    class AuthenticationError < KamateraError; end
    class RequestError < KamateraError; end
    class ResponseParseError < KamateraError; end
  end
end
