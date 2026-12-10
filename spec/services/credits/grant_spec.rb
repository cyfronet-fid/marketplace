# frozen_string_literal: true

require "rails_helper"

RSpec.describe Credits::Grant do
  let(:user) { create(:user) }
  let(:configuration) { Credits::Configuration.new("CREDITS_GRANT_AMOUNT" => "1000", "CREDITS_PERIOD_DAYS" => "90") }
  let(:balance) { user.reload.credit_balance }

  before { freeze_time }

  context "with a user who has no balance" do
    before { described_class.call(user, configuration:) }

    it "gives the Automatic credits" do
      expect(balance).to have_attributes(automatic_amount: 1000, added_amount: 0)
    end

    it "starts the Credit period" do
      expect(balance).to have_attributes(period_started_at: Time.current, period_ends_at: 90.days.from_now)
    end

    it "records the grant" do
      expect(user.credit_transactions).to contain_exactly(
        have_attributes(kind: "grant", automatic_change: 1000, added_change: 0, balance_after: 1000)
      )
    end
  end

  context "with a Credit period that has started" do
    before do
      described_class.call(user, configuration:)
      travel 1.day
      described_class.call(user, configuration:)
    end

    it "gives nothing more" do
      expect(balance).to have_attributes(automatic_amount: 1000, period_ends_at: 89.days.from_now)
    end

    it "records one grant" do
      expect(user.credit_transactions.count).to eq(1)
    end
  end

  context "with Added credits from before the first signed-in request" do
    before do
      create(:credit_balance, user:, added_amount: 300)
      described_class.call(user, configuration:)
    end

    it "keeps the Added credits" do
      expect(balance).to have_attributes(automatic_amount: 1000, added_amount: 300, period_ends_at: 90.days.from_now)
    end

    it "records the balance after the grant" do
      expect(user.credit_transactions.sole).to have_attributes(automatic_change: 1000, balance_after: 1300)
    end
  end

  context "with a signed-in request when the Credit period ends" do
    let(:configuration) do
      Credits::Configuration.new("CREDITS_ENABLED" => "true", "CREDITS_GRANT_AMOUNT" => "1000",
                                 "CREDITS_PERIOD_DAYS" => "90")
    end

    before do
      described_class.call(user, configuration:)
      user.credit_balance.update!(automatic_amount: 600)
      travel 90.days
      described_class.call(user, configuration:)
    end

    it "renews the Automatic credits" do
      expect(balance).to have_attributes(automatic_amount: 1000, period_ends_at: 90.days.from_now)
    end
  end

  it "uses the configured amount and period" do
    described_class.call(user, configuration: Credits::Configuration.new("CREDITS_GRANT_AMOUNT" => "50",
                                                                         "CREDITS_PERIOD_DAYS" => "7"))

    expect(balance).to have_attributes(automatic_amount: 50, period_ends_at: 7.days.from_now)
  end
end
