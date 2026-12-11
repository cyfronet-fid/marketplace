# frozen_string_literal: true

class CreditTransactionPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      user ? scope.where(user:) : scope.none
    end
  end
end
