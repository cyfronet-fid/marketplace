# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Backoffice: the Credit price of an offer", :backend do
  let(:service) { create(:service) }
  let(:offer) { create(:offer, service: service) }
  let(:credits_enabled) { "true" }

  before do
    allow(Mp::Application.config).to receive(:credits)
      .and_return(Credits::Configuration.new("CREDITS_ENABLED" => credits_enabled))
    login_as(create(:user, roles: [:coordinator]))
  end

  context "with the form of a new offer" do
    let(:credits_section) { response.parsed_body.css("[data-e2e='offer-credits']") }

    before { get new_backoffice_service_offer_path(service) }

    it "has a Credits section with the price field" do
      expect(credits_section.css("input[name='offer[credit_price]']")).to be_present
    end

    it "says the price applies only to orders handled in the Marketplace" do
      expect(credits_section.text).to include("The price applies only to orders handled in the Marketplace")
    end
  end

  # The form posts to the summary of a new offer to show the Summary step.
  context "with the Summary step" do
    let(:price) { "50" }
    let(:summary_rows) do
      raise "the summary answered #{response.status}" unless response.ok?

      response.parsed_body.css(".offer-info-data .row").to_h { |row| row.css(".col-6").map { |cell| cell.text.squish } }
    end

    before do
      post backoffice_service_offer_summary_path(service, "new"),
           params: { offer: { order_type: "order_required", internal: "true", credit_price: price } }
    end

    it "shows the price" do
      expect(summary_rows).to include("Credit price" => "50")
    end

    context "with a price that is not a whole number" do
      let(:price) { "2.5" }

      it "shows the price as typed" do
        expect(summary_rows).to include("Credit price" => "2.5")
      end
    end

    context "without a price" do
      let(:price) { "" }

      it "shows no price" do
        expect(summary_rows).to include("Credit price" => "-")
      end
    end

    context "when Credits are off" do
      let(:credits_enabled) { "false" }

      it "hides the price" do
        expect(summary_rows).not_to have_key("Credit price")
      end
    end
  end

  context "when Credits are off" do
    let(:credits_enabled) { "false" }
    let(:offer) { create(:offer, service: service, credit_price: 30) }

    context "with the form" do
      before { get edit_backoffice_service_offer_path(service, offer.iid) }

      it "hides the price field" do
        expect(response.parsed_body.css("input[name='offer[credit_price]']")).to be_empty
      end
    end

    context "when the form is saved" do
      before { patch backoffice_service_offer_path(service, offer.iid), params: { offer: { name: "Renamed" } } }

      it "keeps the price" do
        expect(offer.reload).to have_attributes(name: "Renamed", credit_price: 30)
      end
    end
  end

  context "when the offer is updated with a price" do
    before do
      patch backoffice_service_offer_path(service, offer.iid), params: { offer: { credit_price: "50" } }
    end

    it "redirects to the offers of the service" do
      expect(response).to redirect_to(backoffice_service_offers_path(service))
    end

    it "saves the price" do
      expect(offer.reload.credit_price).to eq(50)
    end
  end

  context "when the price is not a whole number above zero" do
    let(:offer) { create(:offer, service: service, credit_price: 30) }

    %w[0 -5 2.5 abc].each do |price|
      context "with #{price}" do
        before { patch backoffice_service_offer_path(service, offer.iid), params: { offer: { credit_price: price } } }

        it "shows the form again" do
          expect(response).to have_http_status(:bad_request)
        end

        it "shows a message at the price" do
          expect(response.parsed_body.css(".offer_credit_price .invalid-feedback").text).to be_present
        end

        it "keeps the price as it was" do
          expect(offer.reload.credit_price).to eq(30)
        end
      end
    end
  end

  context "when the offer is not ordered through the Marketplace" do
    let(:offer) { create(:offer, service: service, credit_price: 30) }

    {
      "with an external order" => { internal: "false", order_url: "https://example.com/order" },
      "with open access" => { order_type: "open_access", order_url: "https://example.com" }
    }.each do |description, attributes|
      context description do
        before do
          create(:offer, service: service)
          patch backoffice_service_offer_path(service, offer.iid),
                params: { offer: attributes.merge(credit_price: "40") }
        end

        it "saves the offer" do
          expect(response).to redirect_to(backoffice_service_offers_path(service))
        end

        it "clears the price" do
          expect(offer.reload.credit_price).to be_nil
        end
      end
    end
  end

  context "when a Datasource offer is created with a price" do
    let(:datasource) { create(:datasource) }

    before do
      post backoffice_service_offers_path(datasource),
           params: {
             offer: {
               name: "Priced",
               description: "An offer",
               order_type: "order_required",
               internal: "true",
               offer_category_id: create(:service_category).id,
               credit_price: "25"
             }
           }
    end

    it "saves the price" do
      expect(datasource.offers.find_by(name: "Priced").credit_price).to eq(25)
    end
  end

  context "when the price is cleared" do
    let(:offer) { create(:offer, service: service, credit_price: 30) }

    before { patch backoffice_service_offer_path(service, offer.iid), params: { offer: { credit_price: "" } } }

    it "leaves the offer without a price" do
      expect(offer.reload.credit_price).to be_nil
    end
  end
end
