# frozen_string_literal: true

# Changed only through the Credits services, which lock it and record a
# CreditTransaction for every change.
class CreditBalance < ApplicationRecord
  belongs_to :user

  # The opposite of #period_ended?, for checking without loading the balance.
  scope :in_running_period, -> { where("period_ends_at > ?", Time.current) }

  def total
    automatic_amount + added_amount
  end

  # A balance whose period hasn't started yet has not ended one either.
  def period_ended?
    period_ends_at.present? && period_ends_at <= Time.current
  end
end
