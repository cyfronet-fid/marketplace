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

    trait :adjustment do
      kind { :adjustment }
      automatic_change { 0 }
      added_change { 1 }
      reason { "Correction" }
      coordinator factory: :user, roles: [:coordinator]
    end
  end
end
