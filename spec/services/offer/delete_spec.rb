# frozen_string_literal: true

require "rails_helper"

RSpec.describe Offer::Delete, :backend do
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
