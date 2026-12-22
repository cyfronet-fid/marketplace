# frozen_string_literal: true

require "rails_helper"

RSpec.describe Credits::Adjustment do
  let(:user) { create(:user) }
  let(:coordinator) { create(:user, roles: [:coordinator]) }
  let(:configuration) { Credits::Configuration.new("CREDITS_ENABLED" => "true") }
  let(:balance) { user.reload.credit_balance }

  context "with an addition" do
    before do
      create(:credit_balance, user:, automatic_amount: 400, added_amount: 300)
      described_class.call(user, amount: 50, reason: "Project grant", coordinator:, configuration:)
    end

    it "increases the Added credits" do
      expect(balance).to have_attributes(automatic_amount: 400, added_amount: 350)
    end

    it "records the adjustment with its reason and coordinator" do
      expect(user.credit_transactions.sole).to have_attributes(
        kind: "adjustment", automatic_change: 0, added_change: 50, balance_after: 750,
        reason: "Project grant", coordinator:
      )
    end
  end

  context "with a deduction no larger than the Added credits" do
    before do
      create(:credit_balance, user:, automatic_amount: 400, added_amount: 300)
      described_class.call(user, amount: -300, reason: "Mistaken addition", coordinator:, configuration:)
    end

    it "takes only Added credits" do
      expect(balance).to have_attributes(automatic_amount: 400, added_amount: 0)
    end
  end

  context "with a deduction larger than the Added credits" do
    before do
      create(:credit_balance, user:, automatic_amount: 400, added_amount: 300)
      described_class.call(user, amount: -500, reason: "Correction", coordinator:, configuration:)
    end

    it "takes the Added credits first, then Automatic credits" do
      expect(balance).to have_attributes(automatic_amount: 200, added_amount: 0)
    end

    it "records the change to each kind of Credits" do
      expect(user.credit_transactions.sole).to have_attributes(automatic_change: -200, added_change: -300,
                                                               balance_after: 200)
    end
  end

  context "with a deduction larger than the balance" do
    subject(:deduction) { described_class.call(user, amount: -701, reason: "Correction", coordinator:, configuration:) }

    before { create(:credit_balance, user:, automatic_amount: 400, added_amount: 300) }

    it "is refused" do
      expect(deduction).to be(false)
    end

    it "leaves the balance as it was" do
      deduction

      expect(balance).to have_attributes(automatic_amount: 400, added_amount: 300)
    end

    it "records nothing" do
      expect { deduction }.not_to change(CreditTransaction, :count)
    end
  end

  context "with an addition for a user who hasn't visited since Credits were switched on" do
    before { described_class.call(user, amount: 50, reason: "Ready for the project", coordinator:, configuration:) }

    it "gives the Added credits without starting the Credit period" do
      expect(balance).to have_attributes(automatic_amount: 0, added_amount: 50, period_started_at: nil)
    end
  end

  context "with a deduction after the Credit period ended" do
    before do
      travel_to(Time.zone.local(2026, 12, 10, 12))
      create(:credit_balance, user:, automatic_amount: 100, added_amount: 0,
                              period_started_at: 100.days.ago, period_ends_at: 10.days.ago)
    end

    it "deducts from the renewed Automatic credits" do
      described_class.call(user, amount: -600, reason: "Correction", coordinator:, configuration:)

      expect(balance.automatic_amount).to eq(400)
    end
  end

  context "with a deduction refused after the Credit period ended" do
    before do
      travel_to(Time.zone.local(2026, 12, 10, 12))
      create(:credit_balance, user:, automatic_amount: 100, added_amount: 0,
                              period_started_at: 100.days.ago, period_ends_at: 10.days.ago)
      described_class.call(user, amount: -1001, reason: "Correction", coordinator:, configuration:)
    end

    it "leaves the balance as it was" do
      expect(balance).to have_attributes(automatic_amount: 100, period_ends_at: 10.days.ago)
    end

    it "records nothing, not even the renewal" do
      expect(user.credit_transactions).to be_empty
    end
  end

  context "with a deduction for a user who hasn't visited since Credits were switched on" do
    it "is refused without creating a balance" do
      result = described_class.call(user, amount: -1, reason: "Correction", coordinator:, configuration:)

      expect([result, CreditBalance.exists?(user:)]).to eq([false, false])
    end
  end

  context "with a deduction of the whole balance" do
    it "is accepted" do
      create(:credit_balance, user:, automatic_amount: 400, added_amount: 300)

      expect(described_class.call(user, amount: -700, reason: "Correction", coordinator:, configuration:)).to be(true)
    end
  end
end
