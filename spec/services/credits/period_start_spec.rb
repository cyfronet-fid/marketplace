# frozen_string_literal: true

require "rails_helper"

RSpec.describe Credits::PeriodStart do
  let(:user) { create(:user) }
  let(:configuration) do
    Credits::Configuration.new("CREDITS_ENABLED" => "true", "CREDITS_GRANT_AMOUNT" => "1000",
                               "CREDITS_PERIOD_DAYS" => "90")
  end
  let(:started_at) { Time.zone.local(2026, 12, 1, 12) }
  let(:balance) { create(:credit_balance, user:, automatic_amount: 0, added_amount: 300) }

  before do
    freeze_time
    described_class.call(balance, started_at, configuration:)
  end

  it "grants the Automatic credits and keeps the Added credits" do
    expect(balance.reload).to have_attributes(automatic_amount: 1000, added_amount: 300)
  end

  it "starts the Credit period at the given time for the configured length" do
    expect(balance.reload).to have_attributes(period_started_at: started_at, period_ends_at: started_at + 90.days)
  end

  it "records the grant with the balance after it" do
    expect(user.credit_transactions.sole)
      .to have_attributes(kind: "grant", automatic_change: 1000, added_change: 0, balance_after: 1300)
  end
end
