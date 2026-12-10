# frozen_string_literal: true

FactoryBot.define do
  factory :credit_balance do
    user
  end

  factory :credit_transaction do
    user
    kind { :grant }
    automatic_change { 1000 }
    balance_after { 1000 }
  end
end
