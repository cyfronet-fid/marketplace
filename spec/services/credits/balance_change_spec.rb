# frozen_string_literal: true

require "rails_helper"

RSpec.describe Credits::BalanceChange do
  let(:user) { create(:user) }
  let(:balance) { create(:credit_balance, user:, automatic_amount: 400, added_amount: 300) }

  context "with a change to both kinds of Credits" do
    subject(:transaction) do
      described_class.call(balance, kind: :charge, automatic_change: -400, added_change: -50, project_item:)
    end

    let(:project_item) { create(:project_item, project: create(:project, user:)) }

    it "changes the balance by both" do
      transaction

      expect(balance.reload).to have_attributes(automatic_amount: 0, added_amount: 250)
    end

    it "records the change with the balance after it and its Order" do
      expect(transaction).to have_attributes(user_id: user.id, kind: "charge", automatic_change: -400,
                                             added_change: -50, balance_after: 250, project_item:)
    end
  end

  context "with a Credit adjustment" do
    subject(:transaction) do
      described_class.call(balance, kind: :adjustment, added_change: 100, reason: "Correction", coordinator:)
    end

    let(:coordinator) { create(:user, roles: [:coordinator]) }

    it "leaves the other kind of Credits alone" do
      expect(transaction).to have_attributes(automatic_change: 0, added_change: 100, balance_after: 800)
    end

    it "records the reason and the coordinator" do
      expect(transaction).to have_attributes(reason: "Correction", coordinator:)
    end
  end

  context "with a change that would make the balance negative" do
    it "raises" do
      expect { described_class.call(balance, kind: :expiry, automatic_change: -401) }
        .to raise_error(ActiveRecord::StatementInvalid)
    end

    it "records nothing" do
      suppress(ActiveRecord::StatementInvalid) do
        described_class.call(balance, kind: :expiry, automatic_change: -401)
      end

      expect(CreditTransaction.count).to eq(0)
    end
  end
end
