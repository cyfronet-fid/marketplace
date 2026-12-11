# frozen_string_literal: true

# Only the user sees their Credits; coordinators get their own backoffice policy.
class CreditBalancePolicy < ApplicationPolicy
  def show?
    user.present? && record.user_id == user.id
  end
end
