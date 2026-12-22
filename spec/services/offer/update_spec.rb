# frozen_string_literal: true

require "rails_helper"

RSpec.describe Offer::Update, :backend do
  describe "#bundled_offers" do
    it "doesn't send notification if offer non-public" do
      bundled_offer = create(:offer, service: build(:service))
      bundle = create(:bundle, status: "draft", service: build(:service, status: "draft"))

      expect { Bundle::Update.call(bundle, { offers: [bundled_offer] }) }.not_to have_enqueued_mail
    end

    it "sends notification if bundled offers updated" do
      provider1 = build(:provider)
      provider2 = build(:provider)
      bundled_offer1 = build(:offer, service: build(:service, resource_organisation: provider1))
      bundled_offer2 = build(:offer, service: build(:service, resource_organisation: provider1))
      bundled_offer3 = create(:offer, service: build(:service, resource_organisation: provider1))
      bundle_offer = create(:offer, service: build(:service, resource_organisation: provider2))

      bundle = create(:bundle, main_offer: bundle_offer, offers: [bundled_offer1, bundled_offer2])

      # ActionMailer should send one mail to bundled and one to unbundled offer.
      expect { Bundle::Update.call(bundle, { offers: [bundled_offer1, bundled_offer3] }) }.to have_enqueued_mail(
        OfferMailer,
        :offer_bundled
      ).and have_enqueued_mail(OfferMailer, :offer_unbundled)
    end

    it "sends notification if offer unbundled" do
      provider = build(:provider)
      bundled_offer = build(:offer, service: build(:service, resource_organisation: provider))
      bundle_offer = build(:offer, service: build(:service, resource_organisation: provider))

      bundle = create(:bundle, main_offer: bundle_offer, offers: [bundled_offer])

      expect { Offer::Update.call(bundled_offer, { status: "draft" }) }.to have_enqueued_mail(
        OfferMailer,
        :offer_unbundled
      )

      bundled_offer.reload
      bundle.reload

      expect(bundle).to be_draft
    end

    context "when the offer is invalid" do
      let(:provider) { build(:provider) }
      let(:bundled_offer) { build(:offer, service: build(:service, resource_organisation: provider)) }
      let!(:bundle) do
        create(
          :bundle,
          main_offer: build(:offer, service: build(:service, resource_organisation: provider)),
          offers: [bundled_offer]
        )
      end
      let(:invalid_draft) { { status: "draft", order_url: "not a url" } }

      it "tells nobody" do
        expect { described_class.call(bundled_offer, invalid_draft) }.not_to have_enqueued_mail
      end

      it "keeps the bundle" do
        described_class.call(bundled_offer, invalid_draft)

        expect(bundle.reload).to be_published
      end
    end
  end

  describe "watchers of an offer" do
    let(:watcher) { create(:user) }
    let(:offer) { create(:offer, limited_availability: true, availability_count: 0, users: [watcher]) }
    let(:available_again) { { "limited_availability" => true, "availability_count" => 5 } }
    let(:invalid) { available_again.merge("order_url" => "not a url") }

    it "are told when the offer is available again" do
      expect { described_class.call(offer, available_again) }.to have_enqueued_mail(OfferMailer, :notify_watcher)
    end

    it "aren't told when the offer is invalid" do
      expect { described_class.call(offer, invalid) }.not_to have_enqueued_mail
    end

    it "keep watching when the offer is invalid" do
      described_class.call(offer, invalid)

      expect(offer.reload.users).to contain_exactly(watcher)
    end
  end

  it "returns false for an invalid offer" do
    offer = create(:offer)

    expect(described_class.call(offer, { order_url: "not a url" })).to be(false)
  end

  describe "Credit price" do
    let(:offer) { create(:offer, credit_price: 30) }

    it "keeps the price of an offer ordered through the Marketplace" do
      described_class.call(offer, { "name" => "Renamed" })

      expect(offer.reload.credit_price).to eq(30)
    end

    it "clears the price when the offer gets an external order" do
      described_class.call(offer, { "internal" => false, "order_url" => "https://example.com" })

      expect(offer.reload.credit_price).to be_nil
    end

    it "keeps the price of an invalid offer" do
      described_class.call(offer, { "internal" => false, "order_url" => "not a url" })

      expect(offer.reload.credit_price).to eq(30)
    end
  end
end
