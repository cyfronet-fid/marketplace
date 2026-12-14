# frozen_string_literal: true

require "rails_helper"

# Prices stay out of the public Offer API (#3920).
RSpec.describe "Offer API: the Credit price", :backend do
  let(:data_admin_user) { create(:user) }
  let(:service) do
    create(
      :service,
      resource_organisation:
        create(:provider, data_administrators: [create(:data_administrator, email: data_admin_user.email)])
    )
  end
  let(:offer) { create(:offer, service: service, credit_price: 30) }
  let(:headers) { { "X-User-Token" => data_admin_user.authentication_token, "Content-Type" => "application/json" } }

  before do
    create(:default_oms)
    allow(Mp::Application.config).to receive(:credits)
      .and_return(Credits::Configuration.new("CREDITS_ENABLED" => "true"))
  end

  context "when an offer is read" do
    before { get api_v1_resource_offer_path(service.slug, offer.iid), headers: headers }

    it "returns the offer" do
      expect(response.parsed_body).to include("id" => offer.iid)
    end

    it "doesn't return the price" do
      expect(response.parsed_body).not_to have_key("credit_price")
    end
  end

  context "when an offer is updated with a price" do
    before do
      patch api_v1_resource_offer_path(service.slug, offer.iid),
            params: { name: "Renamed", credit_price: 99 }.to_json,
            headers: headers
    end

    it "updates the offer" do
      expect(response).to have_http_status(:ok)
    end

    it "keeps the price as it was" do
      expect(offer.reload).to have_attributes(name: "Renamed", credit_price: 30)
    end
  end
end
