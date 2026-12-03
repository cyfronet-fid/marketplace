# frozen_string_literal: true

require "rails_helper"

RSpec.describe Accounting::Client do
  subject(:client) { described_class.new(configuration: Accounting::Configuration.new(accounting_env)) }

  include_context "with Accounting settings"

  let(:metrics_url) { "https://accounting.example.org/accounting-system/installations/installation-1/metrics" }
  let(:payload) { { metric_definition_id: "cpu-hours", value: 4.5, order_id: "7-1" } }
  let(:token_request) do
    stub_request(:post, "https://proxy.example.org/auth/realms/core/protocol/openid-connect/token").to_return(
      status: 200,
      body: { access_token: "access-token", expires_in: 300 }.to_json,
      headers: { "Content-Type" => "application/json" }
    )
  end
  let(:metric_request) do
    stub_request(:post, metrics_url).to_return(
      status: 201,
      body: { id: "metric-1", order_id: "7-1" }.to_json,
      headers: { "Content-Type" => "application/json" }
    )
  end

  before do
    token_request
    metric_request
  end

  describe "#create_metric" do
    it "posts the Metric to the Installation with the bearer token" do
      client.create_metric("installation-1", payload)

      expect(
        a_request(:post, metrics_url).with(body: payload.to_json, headers: { "Authorization" => "Bearer access-token" })
      ).to have_been_made
    end

    it "returns the stored Metric" do
      expect(client.create_metric("installation-1", payload)).to include("id" => "metric-1")
    end

    it "reuses the token for the next Metric" do
      2.times { client.create_metric("installation-1", payload) }

      expect(token_request).to have_been_made.once
    end

    context "when Accounting rejects the Metric" do
      let(:metric_request) do
        stub_request(:post, metrics_url).to_return(status: 403, body: { message: "Forbidden" }.to_json)
      end

      it "raises an error with the status and the response" do
        expect { client.create_metric("installation-1", payload) }.to raise_error(
          Accounting::Client::Error,
          /403.*Forbidden/
        )
      end
    end

    context "with Accounting disabled" do
      let(:accounting_env) { super().merge("ACCOUNTING_ENABLED" => "false") }

      it "sends nothing" do
        client.create_metric("installation-1", payload)

        expect(a_request(:any, /example\.org/)).not_to have_been_made
      end
    end
  end
end
