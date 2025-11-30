require "spec_helper"

RSpec.describe KamateraApiWrapper::Client do
  let(:client_id) { "abc" }
  let(:client_secret) { "shh" }
  let(:base_url) { "https://console.kamatera.com" }
  let(:client) { described_class.new(client_id: client_id, client_secret: client_secret, base_url: base_url) }

  describe "#authenticate!" do
    it "requests token and stores it" do
      stub = stub_request(:post, "#{base_url}/service/authenticate")
             .with(
               headers: { "Content-Type" => "application/json" },
               body: { clientId: client_id, secret: client_secret }.to_json
             )
               .to_return(status: 200, body: { authentication: "tok", expires: Time.now.to_i + 3600 }.to_json, headers: { "Content-Type" => "application/json" })

      expect(client.authenticate!).to eq(true)
      # token internals are not exposed; call servers to assert token used via WebMock
      stub_request(:get, "#{base_url}/servers")
        .with(headers: { "Authorization" => "Bearer tok" })
        .to_return(status: 200, body: [{ id: "srv-1" }].to_json, headers: { "Content-Type" => "application/json" })

      expect(client.servers).to eq([{"id" => "srv-1"}])
    end
  end

  describe "#servers" do
    it "auto-authenticates when needed" do
      stub_request(:post, "#{base_url}/service/authenticate")
        .to_return(status: 200, body: { authentication: "auto-tok", expires: Time.now.to_i + 3600 }.to_json)

      stub_request(:get, "#{base_url}/servers")
        .with(headers: { "Authorization" => "Bearer auto-tok" })
        .to_return(status: 200, body: [{ id: "s1" }].to_json)

      expect(client.servers).to eq([{"id" => "s1"}])
    end
  end
end
