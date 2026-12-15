# frozen_string_literal: true

# Only coordinators find users and change their Credits; admins, executives
# and data administrators can't hand out Credits.
class Backoffice::CreditBalancePolicy < ApplicationPolicy
  def index?
    coordinator?
  end

  def show?
    coordinator?
  end

  def update?
    coordinator?
  end
end
