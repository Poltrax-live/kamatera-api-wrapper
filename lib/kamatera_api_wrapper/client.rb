# frozen_string_literal: true

require "mutex_m"
require "time"

module KamateraApiWrapper
  # Simple client for Kamatera public API (authentication + servers)
  #
  # Example:
  #   client = KamateraApiWrapper::Client.new(client_id: "...", client_secret: "...")
  #   client.servers
  class Client
    include Mutex_m

    AUTH_PATH = "/service/authenticate".freeze
    DEFAULT_BASE = "https://console.kamatera.com".freeze

    attr_reader :client_id, :client_secret, :base_url, :timeout, :token_expiry_margin

    # options:
    # - base_url: base host (default https://console.kamatera.com)
    # - timeout: seconds for Faraday
    # - token_expiry_margin: seconds to subtract from token expiry to refresh early
    def initialize(client_id:, client_secret:, base_url: DEFAULT_BASE, timeout: 10, token_expiry_margin: 30, faraday: nil)
      super() # Mutex_m
      @client_id = client_id
      @client_secret = client_secret
      @base_url = base_url.chomp("/")
      @timeout = timeout
      @token_expiry_margin = token_expiry_margin

      @faraday = faraday || build_connection
      @token = nil
      @token_expires_at = nil
    end

    # Authenticate immediately (you may call this, but other methods auto-authenticate)
    def authenticate!
      synchronize do
        resp = @faraday.post(AUTH_PATH) do |req|
          req.headers["Content-Type"] = "application/json"
          req.body = MultiJson.dump(clientId: client_id, secret: client_secret)
        end

        unless resp.success?
          raise Errors::AuthenticationError, "Authentication failed (status #{resp.status}): #{resp.body}"
        end

        parsed = parse_json(resp.body)
        token = parsed['authentication']
        token_expires_at = DateTime.strptime(parsed['expires'].to_s, '%s')

        unless token
          raise Errors::ResponseParseError, "No token found in authentication response: #{resp.body}"
        end

        @token = token
        if token_expires_at
          # seconds
          @token_expires_at = token_expires_at
        else
          # fallback: 1 hour
          @token_expires_at = Time.now + 3600
        end
      end

      true
    end

    # Returns array / parsed hash for GET /servers
    def servers(params: nil)
      ensure_authenticated!

      resp = @faraday.get("/service/servers") do |req|
        req.headers["Authorization"] = "Bearer #{token}"
        req.params.update(params) if params
      end

      handle_response(resp)
    end

    # Returns array / parsed hash for GET /servers
    def servers(params: nil)
      ensure_authenticated!

      resp = @faraday.get("/service/servers") do |req|
        req.headers["Authorization"] = "Bearer #{token}"
        req.params.update(params) if params
      end

      handle_response(resp)
    end

    def server(server_id: ,params: nil)
      ensure_authenticated!

      resp = @faraday.get("/service/server/#{server_id}") do |req|
        req.headers["Authorization"] = "Bearer #{token}"
        req.params.update(params) if params
      end

      handle_response(resp)
    end

    def change_server_cpu(server_id:, body:, params: nil)
      ensure_authenticated!

      resp = @faraday.put("/service/server/#{server_id}/cpu") do |req|
        req.headers["Authorization"] = "Bearer #{token}"
        req.headers['Accept'] = 'text/plain'
        req.headers['Content-Type'] =  'application/json'
        req.body = body
        req.params.update(params) if params
      end

      handle_response(resp)
    end

    def change_server_ram(server_id:,body: ,params: nil)
      ensure_authenticated!

      resp = @faraday.put("/service/server/#{server_id}/ram") do |req|
        req.headers["Authorization"] = "Bearer #{token}"
        req.headers['Accept'] = 'text/plain'
        req.headers['Content-Type'] =  'application/json'
        req.body = body
        req.params.update(params) if params
      end

      handle_response(resp)
    end

    def get(path, params: nil)
      ensure_authenticated!

      resp = @faraday.get(path) do |req|
        req.headers["Authorization"] = "Bearer #{token}"
        req.params.update(params) if params
      end

      handle_response(resp)
    end

    private

    def build_connection
      Faraday.new(url: base_url) do |f|
        f.request :retry, max: 2, interval: 0.05
        f.response :raise_error # will raise Faraday::ClientError for 4xx/5xx
        f.adapter Faraday.default_adapter
        f.options.timeout = timeout
        f.options.open_timeout = timeout
      end
    end

    def ensure_authenticated!
      # double-check token presence and expiration; thread-safe
      if token.nil? || token_expired?
        authenticate!
      end
    end

    def token
      @token
    end

    def token_expired?
      return true if @token_expires_at.nil?
      DateTime.now >= (@token_expires_at - token_expiry_margin)
    end

    def handle_response(resp)
      if resp.status >= 200 && resp.status < 300
        parse_json(resp.body)
      else
        raise Errors::RequestError, "API request failed (status #{resp.status}): #{resp.body}"
      end
    rescue MultiJson::ParseError => e
      raise Errors::ResponseParseError, "Failed to parse JSON: #{e.message}"
    rescue Faraday::ClientError => e
      # Faraday might raise error due to response middleware
      raise Errors::RequestError, "HTTP error: #{e.class}: #{e.message}"
    end

    def parse_json(body)
      body = "{}" if body.nil? || body.strip == ""
      MultiJson.load(body)
    rescue MultiJson::ParseError => e
      raise Errors::ResponseParseError, e.message
    end
  end
end
