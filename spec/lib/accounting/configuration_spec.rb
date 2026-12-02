# frozen_string_literal: true

require "rails_helper"

RSpec.describe Accounting::Configuration do
  subject(:configuration) { described_class.new(env) }

  include_context "with Accounting settings"

  let(:accounted_offer_ids) { "12, 34" }

  context "without ACCOUNTING_ENABLED" do
    let(:env) { { "ACCOUNTING_OFFER_IDS" => "12" } }

    it { is_expected.not_to be_enabled }

    it "doesn't account a listed Offer" do
      expect(configuration.accounted_offer?(build_stubbed(:offer, id: 12))).to be(false)
    end
  end

  context "with ACCOUNTING_ENABLED=false and malformed settings" do
    let(:env) { { "ACCOUNTING_ENABLED" => "false", "ACCOUNTING_OFFER_IDS" => "12a" } }

    it { is_expected.not_to be_enabled }
  end

  context "with ACCOUNTING_ENABLED=true without ACCOUNTING_OFFER_IDS" do
    let(:env) { accounting_env.except("ACCOUNTING_OFFER_IDS") }

    it "accounts no Offer" do
      expect(configuration.accounted_offer?(build_stubbed(:offer, id: 12))).to be(false)
    end
  end

  context "with ACCOUNTING_ENABLED=true and an ACCOUNTING_OFFER_IDS entry that is not an ID" do
    let(:env) { accounting_env.merge("ACCOUNTING_OFFER_IDS" => "12, offer-34") }

    it "refuses to boot" do
      expect { configuration }.to raise_error(Accounting::Configuration::Error, /ACCOUNTING_OFFER_IDS must list/)
    end
  end

  %w[
    ACCOUNTING_API_URL
    ACCOUNTING_TOKEN_URL
    ACCOUNTING_CLIENT_ID
    ACCOUNTING_CLIENT_SECRET
    ACCOUNTING_PROJECT_ID
    ACCOUNTING_INSTALLATION_ID
    ACCOUNTING_METRIC_DEFINITION_ID
  ].each do |variable|
    context "with ACCOUNTING_ENABLED=true without #{variable}" do
      let(:env) { accounting_env.merge(variable => " ") }

      it "refuses to boot and names the variable" do
        expect { configuration }.to raise_error(Accounting::Configuration::Error, /#{variable} is required/)
      end
    end
  end

  %w[ACCOUNTING_API_URL ACCOUNTING_TOKEN_URL].each do |variable|
    context "with ACCOUNTING_ENABLED=true and a #{variable} that is not an http(s) URL" do
      let(:env) { accounting_env.merge(variable => "accounting.example.org") }

      it "refuses to boot" do
        expect { configuration }.to raise_error(Accounting::Configuration::Error, /#{variable} must be an absolute/)
      end
    end
  end

  context "with ACCOUNTING_ENABLED=true" do
    let(:env) { accounting_env }

    it { is_expected.to be_enabled }

    it "accounts the listed Offers" do
      expect(configuration.accounted_offer?(build_stubbed(:offer, id: 34))).to be(true)
    end

    it "doesn't account an unlisted Offer" do
      expect(configuration.accounted_offer?(build_stubbed(:offer, id: 56))).to be(false)
    end

    it "exposes the listed Offer IDs" do
      expect(configuration.offer_ids).to eq([12, 34])
    end

    it "exposes the Accounting settings" do
      expect(configuration).to have_attributes(
        token_url: "https://proxy.example.org/auth/realms/core/protocol/openid-connect/token",
        client_id: "marketplace", client_secret: "secret", project_id: "beyond",
        installation_id: "installation-1", metric_definition_id: "cpu-hours"
      )
    end

    it "keeps the path of the API URL, ending it with a slash" do
      expect(configuration.api_url).to eq("https://accounting.example.org/")
    end

    it "keeps the client secret out of inspect" do
      expect(configuration.inspect).not_to include('"secret"')
    end
  end
end
