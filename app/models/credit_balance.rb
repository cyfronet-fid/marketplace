# frozen_string_literal: true

# Changed only through the Credits services, which lock it and record a
# CreditTransaction for every change.
class CreditBalance < ApplicationRecord
  belongs_to :user

  def total
    automatic_amount + added_amount
  end
end
