# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Backoffice: edit an offer", :backend do
  let(:coordinator) { create(:user, roles: [:coordinator]) }
  let(:service) { create(:service) }
  let(:offer) { create(:offer, service: service, name: "Old name") }

  before do
    login_as(coordinator)
    patch backoffice_service_offer_path(service, offer.iid), params: params
  end

  context "when the offer is updated" do
    let(:params) { { offer: { name: "New name" }, commit: "Update Offer" } }

    it "redirects to the offers of the service" do
      expect(response).to redirect_to(backoffice_service_offers_path(service))
    end

    it "renames the offer" do
      expect(offer.reload.name).to eq("New name")
    end

    it "keeps the offer on its service" do
      expect(offer.reload.orderable).to eq(service)
    end
  end

  context "when the offer is invalid" do
    let(:params) { { offer: { name: "New name", order_url: "not a url" }, commit: "Update Offer" } }

    it "shows the form again" do
      expect(response).to have_http_status(:bad_request)
    end

    it "shows the error" do
      expect(response.body).to include("Please review the problems below:").and include("is not a valid URL")
    end

    it "keeps the offer as it was" do
      expect(offer.reload.name).to eq("Old name")
    end
  end

  context "when the offer is saved as a draft" do
    let(:params) { { offer: { name: "Ignored" }, name: "Draft name", save_as_draft: "Save as draft" } }

    it "redirects to the offers of the service" do
      expect(response).to redirect_to(backoffice_service_offers_path(service))
    end

    it "drafts the offer" do
      expect(offer.reload).to be_draft
    end

    it "takes the name of the draft" do
      expect(offer.reload.name).to eq("Draft name")
    end
  end
end
