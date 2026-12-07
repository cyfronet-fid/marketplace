# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Services::ChooseOffersController functionality", type: :request do
  let(:user) { create(:user) }
  let(:provider) { create(:provider) }
  let(:service_category) { create(:service_category) }
  let(:service_resource) { create(:deployable_service, resource_organisation: provider, status: :published) }

  before { sign_in(user) }

  describe "#check_vo_membership!", variant: :marketplace do
    before do
      allow(Checkin::CheckVoMembership).to receive(:call).and_return(check_vo_membership_result)
      create(
        :offer,
        service: nil,
        deployable_service: service_resource,
        offer_category: service_category,
        status: :published
      )
      create(
        :offer,
        service: nil,
        deployable_service: service_resource,
        offer_category: service_category,
        name: "Alternative Offer",
        status: :published
      )
    end

    context "when the status is misconfiguration" do
      let(:check_vo_membership_result) { Checkin::CheckVoMembership::CheckResult.new(status: :misconfiguration) }

      before { get deployable_service_choose_offer_path(service_resource) }

      it "redirects to root" do
        expect(response).to redirect_to(root_path)
      end

      it "sets a misconfiguration alert" do
        expect(flash[:alert]).to eq("We can't verify your VO membership. Please contact admin.")
      end
    end

    context "when the status is session_expired" do
      let(:check_vo_membership_result) { Checkin::CheckVoMembership::CheckResult.new(status: :session_expired) }

      before { get deployable_service_choose_offer_path(service_resource) }

      it "redirects to Check-in to re-authenticate" do
        expect(response).to redirect_to(user_checkin_omniauth_authorize_path)
      end
    end

    context "when the status is verification_failed" do
      let(:check_vo_membership_result) { Checkin::CheckVoMembership::CheckResult.new(status: :verification_failed) }

      before { get deployable_service_choose_offer_path(service_resource) }

      it "redirects to root" do
        expect(response).to redirect_to(root_path)
      end

      it "sets a verification failure alert" do
        expect(flash[:alert]).to eq("Your VO membership verification has failed.")
      end
    end

    context "when the status is not_member" do
      let(:check_vo_membership_result) do
        Checkin::CheckVoMembership::CheckResult.new(status: :not_member, become_vo_member_url: "https://example.com/enroll")
      end

      before { get deployable_service_choose_offer_path(service_resource) }

      it "redirects to the become_vo_member_url" do
        expect(response).to redirect_to("https://example.com/enroll")
      end
    end

    context "when the status is member" do
      let(:check_vo_membership_result) { Checkin::CheckVoMembership::CheckResult.new(status: :member) }

      it "proceeds to the requested action" do
        get deployable_service_choose_offer_path(service_resource)
        expect(response).to have_http_status(:success)
      end
    end

    context "when the status is unrecognized" do
      let(:check_vo_membership_result) { Checkin::CheckVoMembership::CheckResult.new(status: :something_new) }

      before do
        allow(Rails.logger).to receive(:warn)
      end

      it "logs a warning" do
        get deployable_service_choose_offer_path(service_resource)

        expect(Rails.logger).to have_received(:warn).with(
          hash_including("body" => "Unhandled VO membership status: :something_new")
        )
      end

      it "gives the warning an event name" do
        get deployable_service_choose_offer_path(service_resource)

        expect(Rails.logger).to have_received(:warn).with(
          hash_including("event_name" => "checkin.membership_status.unhandled")
        )
      end

      it "proceeds to the requested action" do
        get deployable_service_choose_offer_path(service_resource)
        expect(response).to have_http_status(:success)
      end
    end

    context "when the service returns refreshed tokens" do
      let(:check_vo_membership_result) do
        Checkin::CheckVoMembership::CheckResult.new(
          status: :verification_failed,
          refresh_token: "new-refresh",
          access_token: "new-token"
        )
      end

      before { get deployable_service_choose_offer_path(service_resource) }

      it "syncs the refreshed tokens into the session before redirecting" do
        expect(session.to_h).to include("token" => "new-token", "refresh_token" => "new-refresh")
      end
    end
  end

  describe "the order of a service", variant: :marketplace do
    let(:service) { create(:service, resource_organisation: provider, status: :published) }

    before do
      allow(Checkin::CheckVoMembership).to receive(:call)
      create(:offer, service: service, deployable_service: nil, offer_category: service_category, status: :published)
      create(
        :offer,
        service: service,
        deployable_service: nil,
        offer_category: service_category,
        name: "Alternative Offer",
        status: :published
      )
      get service_choose_offer_path(service)
    end

    it "does not check the VO membership" do
      expect(Checkin::CheckVoMembership).not_to have_received(:call)
    end

    it "proceeds to the requested action" do
      expect(response).to have_http_status(:success)
    end
  end
end
