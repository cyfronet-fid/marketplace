# frozen_string_literal: true

require "rails_helper"

RSpec.describe CreditTransaction do
  let(:transaction) { create(:credit_transaction) }

  it "can't be edited" do
    expect { transaction.update!(balance_after: 5) }.to raise_error(ActiveRecord::ReadOnlyRecord)
  end

  it "can't be deleted" do
    expect { transaction.destroy }.to raise_error(ActiveRecord::ReadOnlyRecord)
  end

  it "refuses a balance below zero" do
    expect { create(:credit_transaction, balance_after: -1) }.to raise_error(
      ActiveRecord::StatementInvalid, /credit_transactions_balance_after_not_negative/
    )
  end

  [nil, ""].each do |reason|
    it "refuses a Credit adjustment with #{reason.inspect} as the reason" do
      expect { create(:credit_transaction, :adjustment, reason:) }.to raise_error(
        ActiveRecord::StatementInvalid, /credit_transactions_adjustment_has_reason/
      )
    end
  end

  %i[charge refund].each do |kind|
    it "refuses a #{kind} without its Order" do
      expect { create(:credit_transaction, kind, project_item: nil) }.to raise_error(
        ActiveRecord::StatementInvalid, /credit_transactions_order_has_project_item/
      )
    end
  end

  it "refuses a second refund of an Order" do
    refund = create(:credit_transaction, :refund)

    expect { create(:credit_transaction, :refund, user: refund.user, project_item: refund.project_item) }
      .to raise_error(ActiveRecord::RecordNotUnique, /index_credit_transactions_one_refund_per_order/)
  end

  it "allows a refund of each Order" do
    refund = create(:credit_transaction, :refund)

    expect { create(:credit_transaction, :refund, user: refund.user) }.not_to raise_error
  end

  describe "names of the Order" do
    context "with a charge" do
      let(:offer) { create(:offer, name: "Small VM", offer_category: create(:service_category, name: "Compute")) }
      let(:charge) { create(:credit_transaction, :charge, project_item: create(:project_item, offer:)) }

      it "names the Order's resource, Offer and the Offer's category" do
        expect(charge).to have_attributes(resource_name: offer.service.name, offer_name: "Small VM",
                                          offer_category_name: "Compute")
      end
    end

    context "with a grant" do
      it "has no names" do
        expect(transaction).to have_attributes(resource_name: nil, offer_name: nil, offer_category_name: nil)
      end
    end

    it "keeps the steps to the names private" do
      expect(transaction.public_methods).not_to include(:service, :offer, :offer_category)
    end
  end

  describe ".newest_first" do
    let(:user) { create(:user) }
    let!(:older) { create(:credit_transaction, user:, created_at: 1.day.ago) }
    let!(:expiry) { create(:credit_transaction, user:, kind: :expiry, created_at: Time.current.change(usec: 0)) }
    let!(:grant) { create(:credit_transaction, user:, created_at: expiry.created_at) }

    it "lists the newest first, and changes made in the same instant last made first" do
      expect(described_class.newest_first).to eq([grant, expiry, older])
    end
  end

  it "keeps the coordinator of a Credit adjustment" do
    adjustment = create(:credit_transaction, :adjustment)

    expect { adjustment.coordinator.destroy }.to raise_error(ActiveRecord::InvalidForeignKey)
  end
end
