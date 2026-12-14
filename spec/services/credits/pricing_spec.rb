# frozen_string_literal: true

require "rails_helper"

RSpec.describe Credits::Pricing do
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
end
