# frozen_string_literal: true

require "rails_helper"

RSpec.describe Offer::Destroy, :backend do
  describe "#bundled_offers" do
    it "doesn't send notification if no bundle offers" do
      destroyed_offer = create(:offer)

      expect { described_class.call(destroyed_offer) }.not_to have_enqueued_mail
    end

    it "sends notification if offer unbundled" do
      provider = build(:provider)
      bundled_offer = build(:offer, service: build(:service, resource_organisation: provider))
      bundle_offer = create(:offer, service: build(:service, resource_organisation: provider))
      bundle = create(:bundle, service: bundle_offer.service, offers: [bundled_offer])

      expect { described_class.call(bundled_offer) }.to have_enqueued_mail(OfferMailer, :offer_unbundled)

      bundle.reload
      expect(bundle).to be_draft
    end

    context "with project items" do
      it "doesn't send notification if no bundle offers" do
        destroyed_offer = create(:offer)
        create(:project_item, offer: destroyed_offer)

        expect { described_class.call(destroyed_offer) }.not_to have_enqueued_mail
      end

      it "sends notification if offer unbundled" do
        provider = build(:provider)
        destroyed_bundled_offer = build(:offer, service: build(:service, resource_organisation: provider))
        bundle_offer = create(:offer, service: build(:service, resource_organisation: provider))
        bundle = create(:bundle, main_offer: bundle_offer, offers: [destroyed_bundled_offer])
        create(:project_item, offer: destroyed_bundled_offer)

        expect { described_class.call(destroyed_bundled_offer) }.to have_enqueued_mail(OfferMailer, :offer_unbundled)

        bundle.reload
        expect(bundle).to be_draft
      end
    end
  end

  describe "when one published offer remains" do
    let(:service) { create(:service) }
    let!(:removed_offer) { create(:offer, service: service) }
    let!(:remaining_offer) { create(:offer, service: service) }

    before { allow(Rails.logger).to receive(:warn) }

    context "when the remaining offer is invalid" do
      # Without a default OMS an offer can't have OMS parameters, thus it is saved without validation.
      let!(:remaining_offer) do
        build(:offer, service: service, oms_params: { "token" => "abc" }).tap { |offer| offer.save(validate: false) }
      end

      it "removes the offer" do
        described_class.call(removed_offer)

        expect(Offer.exists?(removed_offer.id)).to be(false)
      end

      it "logs the invalid remaining offer" do
        described_class.call(removed_offer)

        expect(Rails.logger).to have_received(:warn).with(/offer #{remaining_offer.id}.*oms_params/i)
      end
    end

    context "when the remaining offer is valid" do
      it "logs nothing" do
        described_class.call(removed_offer)

        expect(Rails.logger).not_to have_received(:warn).with(/not updated after an offer removal/)
      end
    end
  end
end
