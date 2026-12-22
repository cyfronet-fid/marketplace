# frozen_string_literal: true

require "rails_helper"

RSpec.describe Credits::LockedBalance do
  let(:user) { create(:user) }
  let(:configuration) do
    Credits::Configuration.new("CREDITS_ENABLED" => "true", "CREDITS_GRANT_AMOUNT" => "1000",
                               "CREDITS_PERIOD_DAYS" => "90")
  end
  let(:balance) { user.reload.credit_balance }
  let(:period_ended_at) { Time.zone.local(2026, 12, 1, 12) }

  before { freeze_time }

  context "with a Credit period that ended a day ago" do
    before do
      create(:credit_balance, user:, automatic_amount: 400, added_amount: 300,
                              period_started_at: period_ended_at - 90.days, period_ends_at: period_ended_at)
      travel_to(period_ended_at + 1.day)
      described_class.call(user, configuration:) { nil }
    end

    it "resets the Automatic credits and keeps the Added credits" do
      expect(balance).to have_attributes(automatic_amount: 1000, added_amount: 300)
    end

    it "starts the next Credit period where the last one ended" do
      expect(balance).to have_attributes(period_started_at: period_ended_at, period_ends_at: period_ended_at + 90.days)
    end

    it "records the expiry and then the grant" do
      expect(user.credit_transactions.order(:id)).to match(
        [have_attributes(kind: "expiry", automatic_change: -400, added_change: 0, balance_after: 300),
         have_attributes(kind: "grant", automatic_change: 1000, added_change: 0, balance_after: 1300)]
      )
    end
  end

  context "with a Credit period that ends now" do
    before do
      create(:credit_balance, user:, automatic_amount: 400,
                              period_started_at: period_ended_at - 90.days, period_ends_at: period_ended_at)
      travel_to(period_ended_at)
    end

    it "gives the use the renewed balance" do
      expect(described_class.call(user, configuration:, &:automatic_amount)).to eq(1000)
    end
  end

  context "with a Credit period that is running" do
    before do
      create(:credit_balance, user:, automatic_amount: 400,
                              period_started_at: period_ended_at - 90.days, period_ends_at: period_ended_at)
      travel_to(period_ended_at - 1.second)
      described_class.call(user, configuration:) { nil }
    end

    it "keeps the Automatic credits and the Credit period" do
      expect(balance).to have_attributes(automatic_amount: 400, period_ends_at: period_ended_at)
    end

    it "records nothing" do
      expect(user.credit_transactions).to be_empty
    end
  end

  context "with no Automatic credits left when the Credit period ends" do
    before do
      create(:credit_balance, user:, automatic_amount: 0, added_amount: 300,
                              period_started_at: period_ended_at - 90.days, period_ends_at: period_ended_at)
      travel_to(period_ended_at + 1.day)
      described_class.call(user, configuration:) { nil }
    end

    it "records the grant only" do
      expect(user.credit_transactions).to contain_exactly(have_attributes(kind: "grant", balance_after: 1300))
    end
  end

  context "with a second use after the renewal" do
    before do
      create(:credit_balance, user:, automatic_amount: 400,
                              period_started_at: period_ended_at - 90.days, period_ends_at: period_ended_at)
      travel_to(period_ended_at + 1.day)
      described_class.call(user, configuration:) { |used| used.update!(automatic_amount: 600) }
      described_class.call(user, configuration:) { nil }
    end

    it "renews only once" do
      expect(balance).to have_attributes(automatic_amount: 600, period_ends_at: period_ended_at + 90.days)
    end
  end

  context "with settings changed during a Credit period" do
    let(:changed) do
      Credits::Configuration.new("CREDITS_ENABLED" => "true", "CREDITS_GRANT_AMOUNT" => "50",
                                 "CREDITS_PERIOD_DAYS" => "7")
    end

    before do
      create(:credit_balance, user:, automatic_amount: 400,
                              period_started_at: period_ended_at - 90.days, period_ends_at: period_ended_at)
    end

    it "keeps the current Credit period" do
      travel_to(period_ended_at - 1.day)
      described_class.call(user, configuration: changed) { nil }

      expect(balance).to have_attributes(automatic_amount: 400, period_ends_at: period_ended_at)
    end

    it "uses them from the next Credit period" do
      travel_to(period_ended_at + 1.day)
      described_class.call(user, configuration: changed) { nil }

      expect(balance).to have_attributes(automatic_amount: 50, period_ends_at: period_ended_at + 7.days)
    end
  end

  context "with Added credits before the user's first signed-in request" do
    before do
      create(:credit_balance, user:, added_amount: 300)
      described_class.call(user, configuration:) { nil }
    end

    it "starts no Credit period" do
      expect(balance).to have_attributes(automatic_amount: 0, added_amount: 300, period_started_at: nil)
    end
  end

  context "with a user who missed two Credit periods" do
    before do
      create(:credit_balance, user:, automatic_amount: 400,
                              period_started_at: period_ended_at - 90.days, period_ends_at: period_ended_at)
      travel_to(period_ended_at + 200.days)
      described_class.call(user, configuration:) { nil }
    end

    it "starts the Credit period that is running now" do
      expect(balance).to have_attributes(automatic_amount: 1000, period_started_at: period_ended_at + 180.days,
                                         period_ends_at: period_ended_at + 270.days)
    end

    it "records one expiry and one grant" do
      expect(user.credit_transactions.order(:id).map(&:kind)).to eq(%w[expiry grant])
    end
  end

  context "with an ended Credit period while Credits are off" do
    before do
      create(:credit_balance, user:, automatic_amount: 400,
                              period_started_at: period_ended_at - 90.days, period_ends_at: period_ended_at)
      travel_to(period_ended_at + 1.day)
      described_class.call(user, configuration: Credits::Configuration.new({})) { nil }
    end

    it "renews nothing" do
      expect(balance).to have_attributes(automatic_amount: 400, period_ends_at: period_ended_at)
    end

    it "records nothing" do
      expect(user.credit_transactions).to be_empty
    end
  end

  context "with a user whose balance exists" do
    before { create(:credit_balance, user:) }

    it "leaves the user to be saved again" do
      described_class.call(user, configuration:) { nil }

      expect { user.update!(last_name: "Lovelace") }.not_to raise_error
    end
  end
end
