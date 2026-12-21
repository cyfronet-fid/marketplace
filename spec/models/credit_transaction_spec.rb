# frozen_string_literal: true

require "rails_helper"

RSpec.describe CreditTransaction do
  let(:transaction) { create(:credit_transaction) }

  it "can't be edited" do
    expect { transaction.update!(balance_after: 5) }.to raise_error(ActiveRecord::ReadOnlyRecord)
  end

  it "can't be deleted" do
    expect { transaction.destroy }.to raise_error(ActiveRecord::ReadOnlyRecord)
  end

  it "refuses a balance below zero" do
    expect { create(:credit_transaction, balance_after: -1) }.to raise_error(
      ActiveRecord::StatementInvalid, /credit_transactions_balance_after_not_negative/
    )
  end
end
