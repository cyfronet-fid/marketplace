# frozen_string_literal: true

require "rails_helper"

RSpec.describe Credits::Overview do
  subject(:overview) { described_class.new(balance) }

  before { freeze_time }

  context "with a Credit period that has ended" do
    let(:balance) { build(:credit_balance, period_started_at: 91.days.ago, period_ends_at: 1.day.ago) }

    it("has no days left") { expect(overview.days_until_renewal).to eq(0) }
  end

  context "with part of a day left" do
    let(:balance) { build(:credit_balance, period_started_at: 90.days.ago, period_ends_at: 1.hour.from_now) }

    it("counts it as a day") { expect(overview.days_until_renewal).to eq(1) }
  end

  context "with Added credits only, before the first signed-in request" do
    let(:balance) { build(:credit_balance, added_amount: 300) }

    it { is_expected.to have_attributes(available: 300, used_in_period: 0, days_until_renewal: nil) }
  end

  context "with a refund of an Order charged in this Credit period" do
    let(:balance) { create(:credit_balance, period_started_at: 10.days.ago, period_ends_at: 80.days.from_now) }

    before do
      charge = create(:credit_transaction, :charge, user: balance.user, automatic_change: -30, created_at: 2.days.ago)
      create(:credit_transaction, :charge, user: balance.user, automatic_change: -20, created_at: 1.day.ago)
      create(:credit_transaction, :refund, user: balance.user, project_item: charge.project_item, automatic_change: 30)
    end

    it("subtracts the refund from the Credits used") { expect(overview.used_in_period).to eq(20) }
  end

  context "with a refund of an Order charged in an earlier Credit period" do
    let(:balance) { create(:credit_balance, period_started_at: 10.days.ago, period_ends_at: 80.days.from_now) }

    before do
      charge = create(:credit_transaction, :charge, user: balance.user, automatic_change: 0, added_change: -20,
                                                    created_at: 20.days.ago)
      create(:credit_transaction, :refund, user: balance.user, project_item: charge.project_item,
                                           automatic_change: 0, added_change: 20)
    end

    it("doesn't count it, as the charge isn't counted either") { expect(overview.used_in_period).to eq(0) }
  end
end
