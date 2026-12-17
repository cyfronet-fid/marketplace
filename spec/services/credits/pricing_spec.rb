# frozen_string_literal: true

require "rails_helper"

RSpec.describe Credits::Pricing do
  let(:configuration) { Credits::Configuration.new("CREDITS_ENABLED" => "true") }

  describe ".priceable? and .price" do
    shared_examples "priced" do
      it "can have a price and costs it" do
        expect([described_class.priceable?(offer), described_class.price(offer)]).to eq([true, 30])
      end
    end

    shared_examples "free" do
      it "can't have a price and costs nothing" do
        expect([described_class.priceable?(offer), described_class.price(offer)]).to eq([false, nil])
      end
    end

    context "with an offer of a Service ordered through the Marketplace" do
      let(:offer) { build(:offer, credit_price: 30) }

      it_behaves_like "priced"
    end

    context "with an offer of a Datasource ordered through the Marketplace" do
      let(:offer) { build(:offer, service: build(:datasource), credit_price: 30) }

      it_behaves_like "priced"
    end

    context "with an offer with an external order that holds a price" do
      let(:offer) { build(:offer, internal: false, order_url: "https://example.com", credit_price: 30) }

      it_behaves_like "free"
    end

    context "with an open access offer that holds a price" do
      let(:offer) { build(:offer, order_type: :open_access, credit_price: 30) }

      it_behaves_like "free"
    end

    context "with an offer of a Deployable Service that holds a price" do
      let(:offer) { build(:offer, deployable_service: build(:deployable_service), credit_price: 30) }

      it_behaves_like "free"
    end

    context "with an offer without a price" do
      it "costs nothing" do
        expect(described_class.price(build(:offer))).to be_nil
      end
    end
  end

  describe ".order_price" do
    let(:offer) { create(:offer, credit_price: 300) }

    it "is the price of the Order's Offer" do
      expect(described_class.order_price(build(:project_item, offer:), configuration:)).to eq(300)
    end

    it "is nil for an Order of a bundle, which isn't charged yet" do
      bundle = create(:bundle, main_offer: offer, offers: [create(:offer)])

      expect(described_class.order_price(build(:project_item, offer:, bundle:), configuration:)).to be_nil
    end

    context "when Credits are off" do
      let(:configuration) { Credits::Configuration.new("CREDITS_ENABLED" => "false") }

      it "is nil" do
        expect(described_class.order_price(build(:project_item, offer:), configuration:)).to be_nil
      end
    end
  end
end
