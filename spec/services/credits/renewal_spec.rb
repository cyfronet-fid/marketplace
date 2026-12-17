# frozen_string_literal: true

require "rails_helper"

RSpec.describe Credits::Renewal do
  let(:user) { create(:user) }
  let(:configuration) do
    Credits::Configuration.new("CREDITS_ENABLED" => "true", "CREDITS_GRANT_AMOUNT" => "1000",
                               "CREDITS_PERIOD_DAYS" => "90")
  end
  let(:period_ended_at) { Time.zone.local(2026, 12, 1, 12) }
  let(:automatic_amount) { 400 }
  let(:balance) do
    create(:credit_balance, user:, automatic_amount:, added_amount: 300,
                            period_started_at: period_ended_at - 90.days, period_ends_at: period_ended_at)
  end

  before { freeze_time }

  context "with a Credit period that ended a day ago" do
    before do
      travel_to(period_ended_at + 1.day)
      described_class.call(balance, configuration:)
    end

    it "expires the Automatic credits, grants new ones and keeps the Added credits" do
      expect(balance.reload).to have_attributes(automatic_amount: 1000, added_amount: 300)
    end

    it "starts the next Credit period where the last one ended" do
      expect(balance.reload)
        .to have_attributes(period_started_at: period_ended_at, period_ends_at: period_ended_at + 90.days)
    end

    it "records the expiry and then the grant" do
      expect(user.credit_transactions.order(:id)).to match(
        [have_attributes(kind: "expiry", automatic_change: -400, added_change: 0, balance_after: 300),
         have_attributes(kind: "grant", automatic_change: 1000, added_change: 0, balance_after: 1300)]
      )
    end
  end

  context "with no Automatic credits left" do
    let(:automatic_amount) { 0 }

    before do
      travel_to(period_ended_at + 1.day)
      described_class.call(balance, configuration:)
    end

    it "records only the grant" do
      expect(user.credit_transactions.pluck(:kind)).to eq(["grant"])
    end
  end

  context "with Credit periods missed in between" do
    before do
      travel_to(period_ended_at + 200.days)
      described_class.call(balance, configuration:)
    end

    it "starts the period that is running now" do
      expect(balance.reload)
        .to have_attributes(period_started_at: period_ended_at + 180.days, period_ends_at: period_ended_at + 270.days)
    end

    it "grants Automatic credits once" do
      expect(user.credit_transactions.grant.count).to eq(1)
    end
  end

  context "with a Credit period that ends now" do
    before do
      travel_to(period_ended_at)
      described_class.call(balance, configuration:)
    end

    it "renews it" do
      expect(balance.reload.period_started_at).to eq(period_ended_at)
    end
  end

  context "with a Credit period that is still running" do
    before do
      travel_to(period_ended_at - 1.second)
      described_class.call(balance, configuration:)
    end

    it "changes nothing" do
      expect([balance.reload.automatic_amount, user.credit_transactions.count]).to eq([400, 0])
    end
  end

  context "with a balance whose Credit period hasn't started" do
    let(:balance) { create(:credit_balance, user:, automatic_amount: 0, added_amount: 300) }

    before { described_class.call(balance, configuration:) }

    it "changes nothing" do
      expect([balance.reload.automatic_amount, user.credit_transactions.count]).to eq([0, 0])
    end
  end
end
