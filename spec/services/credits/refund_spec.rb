# frozen_string_literal: true

require "rails_helper"

RSpec.describe Credits::Refund do
  subject(:refund) { described_class.call(project_item, configuration:) }

  let(:user) { create(:user) }
  let(:configuration) { Credits::Configuration.new("CREDITS_ENABLED" => "true") }
  let(:project_item) { create(:project_item, project: create(:project, user:)) }

  context "with an Order charged in the current Credit period" do
    before do
      create(:credit_balance, user:, automatic_amount: 100, added_amount: 10,
                              period_started_at: 10.days.ago, period_ends_at: 80.days.from_now)
      create(:credit_transaction, :charge, user:, project_item:, automatic_change: -30, added_change: -20,
                                           balance_after: 110, created_at: 2.days.ago)
      refund
    end

    it "returns each kind of Credits to the kind it came from" do
      expect(user.reload.credit_balance).to have_attributes(automatic_amount: 130, added_amount: 30)
    end

    it "records the refund for the Order" do
      expect(user.credit_transactions.refund.sole).to have_attributes(
        automatic_change: 30, added_change: 20, balance_after: 160, project_item:
      )
    end
  end

  context "with an Order charged in a Credit period that has ended since" do
    before do
      create(:credit_balance, user:, automatic_amount: 100, added_amount: 10,
                              period_started_at: 100.days.ago, period_ends_at: 10.days.ago)
      create(:credit_transaction, :charge, user:, project_item:, automatic_change: -30, added_change: -20,
                                           balance_after: 110, created_at: 20.days.ago)
      refund
    end

    it "renews the Credit period first, then returns only the Added credits" do
      expect(user.reload.credit_balance).to have_attributes(automatic_amount: 1000, added_amount: 30)
    end

    it "records only the Added credits in the refund" do
      expect(user.credit_transactions.refund.sole).to have_attributes(automatic_change: 0, added_change: 20)
    end
  end

  context "with an Order charged before the current Credit period" do
    before do
      create(:credit_balance, user:, automatic_amount: 1000, added_amount: 0,
                              period_started_at: 5.days.ago, period_ends_at: 85.days.from_now)
      create(:credit_transaction, :charge, user:, project_item:, automatic_change: -30, added_change: -20,
                                           balance_after: 0, created_at: 20.days.ago)
      refund
    end

    it "returns only the Added credits" do
      expect(user.reload.credit_balance).to have_attributes(automatic_amount: 1000, added_amount: 20)
    end
  end

  context "with only Automatic credits charged before the current Credit period" do
    before do
      create(:credit_balance, user:, automatic_amount: 1000, period_started_at: 5.days.ago,
                              period_ends_at: 85.days.from_now)
      create(:credit_transaction, :charge, user:, project_item:, automatic_change: -30, balance_after: 0,
                                           created_at: 20.days.ago)
      refund
    end

    it "records no refund, as nothing is returned" do
      expect(user.credit_transactions.refund).to be_empty
    end
  end

  context "with an Order refunded before" do
    before do
      create(:credit_balance, user:, automatic_amount: 130, period_started_at: 10.days.ago,
                              period_ends_at: 80.days.from_now)
      create(:credit_transaction, :charge, user:, project_item:, automatic_change: -30, balance_after: 100)
      create(:credit_transaction, :refund, user:, project_item:, automatic_change: 30, balance_after: 130)
      refund
    end

    it "refunds nothing more" do
      expect(user.reload.credit_balance.automatic_amount).to eq(130)
    end
  end

  context "with an Order that was never charged" do
    before { refund }

    it "doesn't create a balance" do
      expect(user.reload.credit_balance).to be_nil
    end
  end

  # Credits for a closed Order paid for a resource that was used, even if the
  # Order was reopened before it was rejected.
  context "with an Order that was closed before" do
    before do
      create(:credit_balance, user:, automatic_amount: 100, period_started_at: 10.days.ago,
                              period_ends_at: 80.days.from_now)
      create(:credit_transaction, :charge, user:, project_item:, automatic_change: -30, balance_after: 100)
      project_item.update!(status: "closed", status_type: :closed)
      project_item.update!(status: "registered", status_type: :registered)
      refund
    end

    it "refunds nothing" do
      expect(user.credit_transactions.refund).to be_empty
    end
  end

  # Each Order of a bundle has a charge of its own.
  context "with one rejected Order of a bundle" do
    before do
      create(:credit_balance, user:, automatic_amount: 50, period_started_at: 10.days.ago,
                              period_ends_at: 80.days.from_now)
      create(:credit_transaction, :charge, user:, project_item:, automatic_change: -30, balance_after: 70)
      create(:credit_transaction, :charge, user:, automatic_change: -20, balance_after: 50,
                                           project_item: create(:project_item, project: project_item.project,
                                                                               parent_id: project_item.id))
      refund
    end

    it "refunds only that Order" do
      expect(user.reload.credit_balance.automatic_amount).to eq(80)
    end
  end

  context "when Credits are off" do
    let(:configuration) { Credits::Configuration.new("CREDITS_ENABLED" => "false") }

    before do
      create(:credit_balance, user:, automatic_amount: 100, added_amount: 10,
                              period_started_at: 10.days.ago, period_ends_at: 80.days.from_now)
      create(:credit_transaction, :charge, user:, project_item:, automatic_change: -30, added_change: -20,
                                           balance_after: 110, created_at: 2.days.ago)
      refund
    end

    it "still refunds the Order" do
      expect(user.reload.credit_balance).to have_attributes(automatic_amount: 130, added_amount: 30)
    end
  end

  context "when Credits are off and the Credit period has ended" do
    let(:configuration) { Credits::Configuration.new("CREDITS_ENABLED" => "false") }

    before do
      create(:credit_balance, user:, automatic_amount: 100, added_amount: 10,
                              period_started_at: 100.days.ago, period_ends_at: 10.days.ago)
      create(:credit_transaction, :charge, user:, project_item:, automatic_change: -30, added_change: -20,
                                           balance_after: 110, created_at: 20.days.ago)
      refund
    end

    it "renews nothing and returns only the Added credits" do
      expect(user.reload.credit_balance).to have_attributes(automatic_amount: 100, added_amount: 30)
    end
  end
end
