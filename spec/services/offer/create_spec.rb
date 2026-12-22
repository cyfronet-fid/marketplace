# frozen_string_literal: true

require "rails_helper"

RSpec.describe Offer::Create, :backend do
  let!(:service) { create(:service) }
  let(:offer) { build(:offer, service: service) }

  before do
    allow(Mp::Variant).to receive(:pl?).and_return(pl)
    clear_enqueued_jobs
    described_class.call(offer)
  end

  context "when running as pl" do
    let(:pl) { true }

    it "saves the offer" do
      expect(offer).to be_persisted
    end

    it "pushes the service to ESS after saving the offer" do
      expect(Ess::UpdateJob).to have_been_enqueued.with(hash_including("data_type" => "service"))
    end
  end

  context "when running outside pl" do
    let(:pl) { false }

    it "saves the offer" do
      expect(offer).to be_persisted
    end

    it "does not push the service to ESS" do
      expect(Ess::UpdateJob).not_to have_been_enqueued.with(hash_including("data_type" => "service"))
    end
  end

  context "with a Credit price" do
    let(:pl) { false }

    context "when the offer is ordered through the Marketplace" do
      let(:offer) { build(:offer, service: service, credit_price: 30) }

      it "keeps the price" do
        expect(offer.reload.credit_price).to eq(30)
      end
    end

    context "when the offer has an external order" do
      let(:offer) do
        build(:offer, service: service, internal: false, order_url: "https://example.com", credit_price: 30)
      end

      it "clears the price" do
        expect(offer.reload.credit_price).to be_nil
      end
    end
  end
end
