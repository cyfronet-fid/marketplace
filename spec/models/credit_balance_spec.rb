# frozen_string_literal: true

require "rails_helper"

RSpec.describe CreditBalance do
  let(:balance) { create(:credit_balance) }

  it "allows one balance per user" do
    expect { build(:credit_balance, user: balance.user).save(validate: false) }.to raise_error(
      ActiveRecord::RecordNotUnique
    )
  end

  it "refuses Automatic credits below zero" do
    expect { balance.update(automatic_amount: -1) }.to raise_error(
      ActiveRecord::StatementInvalid, /credit_balances_automatic_amount_not_negative/
    )
  end

  it "refuses Added credits below zero" do
    expect { balance.update(added_amount: -1) }.to raise_error(
      ActiveRecord::StatementInvalid, /credit_balances_added_amount_not_negative/
    )
  end

  describe "Credit period" do
    let(:ends_at) { Time.zone.local(2026, 12, 1, 12) }
    let(:balance) { create(:credit_balance, period_started_at: ends_at - 90.days, period_ends_at: ends_at) }

    before { balance }

    it "is running until it ends" do
      travel_to(ends_at - 1.second)

      expect([balance.period_ended?, described_class.in_running_period.exists?(balance.id)]).to eq([false, true])
    end

    it "has ended when it ends" do
      travel_to(ends_at)

      expect([balance.period_ended?, described_class.in_running_period.exists?(balance.id)]).to eq([true, false])
    end

    it "has neither ended nor is running before it starts" do
      balance.update!(period_started_at: nil, period_ends_at: nil)

      expect([balance.period_ended?, described_class.in_running_period.exists?(balance.id)]).to eq([false, false])
    end
  end
end
