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
end
