# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Service page: the Credit price of offers", :backend do
  let(:service) { create(:service) }
  let(:credits_enabled) { "true" }
  let(:prices) do
    raise "#{request.path} answered #{response.status}" unless response.ok?

    response.parsed_body.css(".resource-offers").to_h do |card|
      [card.css(".card-title").children.first.text.squish, card.css("[data-e2e='offer-credit-price']").text.squish]
    end
  end

  before do
    stub_request(:post, %r{/similar_services/recommendation})
      .to_return(status: 200, body: { recommendations: [] }.to_json, headers: { "Content-Type" => "application/json" })
    allow(Mp::Application.config).to receive(:credits)
      .and_return(Credits::Configuration.new("CREDITS_ENABLED" => credits_enabled))
    create(:offer, service: service, name: "Priced", credit_price: 50)
    create(:offer, service: service, name: "Free")
  end

  context "with a signed-out visitor" do
    before { get service_offers_path(service) }

    it "shows the price of each offer that has one" do
      expect(prices).to eq("Priced" => "50 Credits", "Free" => "")
    end
  end

  context "with a signed-in user" do
    before do
      login_as(create(:user))
      get service_offers_path(service)
    end

    it "shows the price of each offer that has one" do
      expect(prices).to eq("Priced" => "50 Credits", "Free" => "")
    end
  end

  # A draft saves without validation, so it can keep a price an offer with an external order can't have.
  context "with an offer that holds a price it can't have" do
    before do
      build(:offer, service: service, name: "External", internal: false, credit_price: 30).save(validate: false)
      get service_offers_path(service)
    end

    it "doesn't show that price" do
      expect(prices).to include("External" => "")
    end
  end

  context "when Credits are off" do
    let(:credits_enabled) { "false" }

    before { get service_offers_path(service) }

    it "shows no prices" do
      expect(prices).to eq("Priced" => "", "Free" => "")
    end
  end

  context "with bundles" do
    let(:bundle_prices) do
      response.parsed_body.css(".bundle").to_h do |box|
        [box.css(".card-title a").first.text.squish, box.css("[data-e2e='bundle-credit-price']").text.squish]
      end
    end

    before do
      priced = Offer.find_by!(name: "Priced")
      free = Offer.find_by!(name: "Free")
      other = create(:offer, credit_price: 20)
      external = build(:offer, internal: false, credit_price: 99).tap { |o| o.save(validate: false) }
      create(:bundle, name: "Priced bundle", main_offer: priced, offers: [other, external])
      create(:bundle, name: "Free bundle", main_offer: free, offers: [create(:offer)])
      get service_offers_path(service)
    end

    it "shows the total price of each bundle whose Offers have prices" do
      expect(bundle_prices).to eq("Priced bundle" => "Total: 70 Credits", "Free bundle" => "")
    end
  end
end
