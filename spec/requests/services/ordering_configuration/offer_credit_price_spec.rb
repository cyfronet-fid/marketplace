# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Ordering configuration: the Credit price of an offer", :backend do
  let(:user) { create(:user) }
  let(:service) do
    create(
      :service,
      resource_organisation: create(:provider, data_administrators: [create(:data_administrator, email: user.email)])
    )
  end
  let!(:offer) { create(:offer, service: service) }
  let(:credits_enabled) { "true" }
  let(:price_field) { response.parsed_body.css("input[name='offer[credit_price]']") }

  before do
    allow(Mp::Application.config).to receive(:credits)
      .and_return(Credits::Configuration.new("CREDITS_ENABLED" => credits_enabled))
    login_as(user)
  end

  context "when the service has several offers" do
    before { create(:offer, service: service) }

    context "with the form" do
      before { get edit_service_ordering_configuration_offer_path(service, offer) }

      it "has the price field" do
        expect(price_field).to be_present
      end
    end

    context "when the offer is updated with a price" do
      before do
        patch service_ordering_configuration_offer_path(service, offer), params: { offer: { credit_price: "50" } }
      end

      it "saves the price" do
        expect(offer.reload.credit_price).to eq(50)
      end
    end

    context "when the price is invalid" do
      before do
        patch service_ordering_configuration_offer_path(service, offer), params: { offer: { credit_price: "0" } }
      end

      it "shows the form again" do
        expect(response).to have_http_status(:bad_request)
      end

      it "shows a message at the price" do
        expect(response.parsed_body.css(".offer_credit_price .invalid-feedback").text).to be_present
      end
    end
  end

  # A service with one offer has a shorter form.
  context "when the service has one offer" do
    context "with the form" do
      before { get edit_service_ordering_configuration_offer_path(service, offer) }

      it "has the price field" do
        expect(price_field).to be_present
      end

      it "says the price applies only to orders handled in the Marketplace" do
        expect(response.parsed_body.css("[data-e2e='offer-credits']").text)
          .to include("The price applies only to orders handled in the Marketplace")
      end
    end

    context "when the offer is updated with a price" do
      before do
        patch service_ordering_configuration_offer_path(service, offer), params: { offer: { credit_price: "50" } }
      end

      it "saves the price" do
        expect(offer.reload.credit_price).to eq(50)
      end
    end

    context "when the price is invalid" do
      before do
        patch service_ordering_configuration_offer_path(service, offer), params: { offer: { credit_price: "0" } }
      end

      it "shows the form again" do
        expect(response).to have_http_status(:bad_request)
      end

      it "shows a message at the price" do
        expect(response.parsed_body.css(".offer_credit_price .invalid-feedback").text).to be_present
      end
    end

    context "when Credits are off" do
      let(:credits_enabled) { "false" }

      before { get edit_service_ordering_configuration_offer_path(service, offer) }

      it "hides the price field" do
        expect(price_field).to be_empty
      end
    end
  end
end
