# frozen_string_literal: true

require "rails_helper"

RSpec.describe Accounting::Configuration do
  subject(:configuration) { described_class.new(env) }

  context "without ACCOUNTING_ENABLED" do
    let(:env) { { "ACCOUNTING_OFFER_IDS" => "12" } }

    it { is_expected.not_to be_enabled }

    it "doesn't account a listed Offer" do
      expect(configuration.accounted_offer?(build_stubbed(:offer, id: 12))).to be(false)
    end
  end

  context "with ACCOUNTING_ENABLED=false and a malformed ACCOUNTING_OFFER_IDS" do
    let(:env) { { "ACCOUNTING_ENABLED" => "false", "ACCOUNTING_OFFER_IDS" => "12a" } }

    it { is_expected.not_to be_enabled }
  end

  context "with ACCOUNTING_ENABLED=true without ACCOUNTING_OFFER_IDS" do
    let(:env) { { "ACCOUNTING_ENABLED" => "true" } }

    it "accounts no Offer" do
      expect(configuration.accounted_offer?(build_stubbed(:offer, id: 12))).to be(false)
    end
  end

  context "with ACCOUNTING_ENABLED=true and an ACCOUNTING_OFFER_IDS entry that is not an ID" do
    let(:env) { { "ACCOUNTING_ENABLED" => "true", "ACCOUNTING_OFFER_IDS" => "12, offer-34" } }

    it "refuses to boot" do
      expect { configuration }.to raise_error(Accounting::Configuration::Error, /ACCOUNTING_OFFER_IDS must list/)
    end
  end

  context "with ACCOUNTING_ENABLED=true" do
    let(:env) { { "ACCOUNTING_ENABLED" => "true", "ACCOUNTING_OFFER_IDS" => "12, 34" } }

    it { is_expected.to be_enabled }

    it "accounts the listed Offers" do
      expect(configuration.accounted_offer?(build_stubbed(:offer, id: 34))).to be(true)
    end

    it "doesn't account an unlisted Offer" do
      expect(configuration.accounted_offer?(build_stubbed(:offer, id: 56))).to be(false)
    end
  end
end
