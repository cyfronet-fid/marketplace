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

    # A charge or a refund holds its Order.
    trait :with_order do
      project_item { association(:project_item, project: association(:project, user:)) }
    end

    trait :charge do
      with_order
      kind { :charge }
      automatic_change { -100 }
      balance_after { 900 }
    end

    trait :refund do
      with_order
      kind { :refund }
      automatic_change { 100 }
      balance_after { 1000 }
    end

    trait :adjustment do
      kind { :adjustment }
      automatic_change { 0 }
      added_change { 1 }
      reason { "Correction" }
      coordinator factory: :user, roles: [:coordinator]
    end
  end
end
