# frozen_string_literal: true

require "rails_helper"

RSpec.describe Offer::Publish, :backend do
  before { described_class.call(offer) }

  context "with a draft ordered through the Marketplace" do
    let(:offer) { create(:offer, status: :draft, credit_price: 30) }

    it "publishes the offer with its Credit price" do
      expect(offer.reload).to have_attributes(status: "published", credit_price: 30)
    end
  end

  # A draft saves without validation, so it can hold a price it can't have.
  context "with a draft that holds a price it can't have" do
    let(:offer) do
      build(:offer, status: :draft, internal: false, order_url: "https://example.com", credit_price: 30)
        .tap { |draft| draft.save(validate: false) }
    end

    it "publishes the offer without the price" do
      expect(offer.reload).to have_attributes(status: "published", credit_price: nil)
    end
  end
end
