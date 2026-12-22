# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Ordering configuration: edit an offer", :backend do
  let(:user) { create(:user) }
  let(:service) do
    create(
      :service,
      resource_organisation: create(:provider, data_administrators: [create(:data_administrator, email: user.email)])
    )
  end
  let!(:offer) { create(:offer, service: service, name: "Old name") }

  before { login_as(user) }

  context "when the service has several offers" do
    before do
      create(:offer, service: service)
      patch service_ordering_configuration_offer_path(service, offer), params: params
    end

    context "when the offer is updated" do
      let(:params) { { offer: { name: "New name", from: "backoffice_service" } } }

      it "redirects to the ordering configuration" do
        expect(response).to redirect_to(service_ordering_configuration_path(service, from: "backoffice_service"))
      end

      it "renames the offer" do
        expect(offer.reload.name).to eq("New name")
      end
    end

    context "when the offer is invalid" do
      let(:params) { { offer: { name: "New name", order_url: "not a url", from: "backoffice_service" } } }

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
  end

  # A service with one offer has a shorter form, with the OMS and the parameters only.
  context "when the service has one offer" do
    let(:oms) { create(:oms, custom_params: { "token" => { "mandatory" => true, "default" => "abc" } }) }

    before { patch service_ordering_configuration_offer_path(service, offer), params: params }

    context "when the offer is updated" do
      let(:params) { { offer: { primary_oms_id: oms.id, oms_params: { token: "xyz" } } } }

      it "redirects to the ordering configuration" do
        expect(response).to redirect_to(service_ordering_configuration_path(service))
      end

      it "saves the OMS" do
        expect(offer.reload.primary_oms).to eq(oms)
      end
    end

    context "when the offer is invalid" do
      let(:params) { { offer: { primary_oms_id: oms.id, oms_params: { token: "" } } } }

      it "shows the form again" do
        expect(response).to have_http_status(:bad_request)
      end

      # The form marks the missing OMS parameter.
      it "shows the error" do
        expect(response.body).to include("Please review the problems below:")
          .and match(/<input class="[^"]*is-invalid[^"]*"[^>]*id="offer_oms_params_token"/)
      end

      it "keeps the offer as it was" do
        expect(offer.reload.primary_oms).to be_nil
      end
    end
  end
end
