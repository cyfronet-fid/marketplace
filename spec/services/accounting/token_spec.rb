# frozen_string_literal: true

require "rails_helper"

RSpec.describe Accounting::Token do
  subject(:token) { described_class.new(configuration: Accounting::Configuration.new(accounting_env)) }

  include_context "with Accounting settings"

  let(:token_url) { "https://proxy.example.org/auth/realms/core/protocol/openid-connect/token" }
  let(:token_request) do
    stub_request(:post, token_url).with(
      body: { grant_type: "client_credentials", client_id: "marketplace", client_secret: "secret" }
    )
  end

  context "when the Core Proxy issues a token" do
    before do
      token_request.to_return(
        { status: 200, body: { access_token: "first", expires_in: 300 }.to_json,
          headers: { "Content-Type" => "application/json" } },
        { status: 200, body: { access_token: "second", expires_in: 300 }.to_json,
          headers: { "Content-Type" => "application/json" } }
      )
    end

    it "obtains it with the service account's client credentials" do
      expect(token.access_token).to eq("first")
    end

    it "reuses it until it expires" do
      token.access_token
      travel 4.minutes

      expect(token.access_token).to eq("first")
    end

    it "requests it once while it is valid" do
      2.times { token.access_token }

      expect(token_request).to have_been_made.once
    end

    it "requests a new one once it expires" do
      token.access_token
      travel 5.minutes

      expect(token.access_token).to eq("second")
    end
  end

  context "when the Core Proxy refuses the client" do
    before { token_request.to_return(status: 401, body: { error: "unauthorized_client" }.to_json) }

    it "raises a request error" do
      expect { token.access_token }.to raise_error(Accounting::Token::RequestError, /401/)
    end
  end

  context "when the response has no access token" do
    before do
      token_request.to_return(status: 200, body: { expires_in: 300 }.to_json,
                              headers: { "Content-Type" => "application/json" })
    end

    it "raises a request error" do
      expect { token.access_token }.to raise_error(Accounting::Token::RequestError, /access_token/)
    end
  end
end
