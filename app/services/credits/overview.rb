# frozen_string_literal: true

# The numbers of the "My credits" cards for one Credit balance.
class Credits::Overview
  def initialize(balance)
    @balance = balance
  end

  def available
    @balance.total
  end

  # Charges since the Credit period started, minus their refunds. A refund of
  # an Order charged in an earlier period isn't counted: neither is its charge.
  def used_in_period
    return 0 if @balance.period_started_at.nil?

    in_period = CreditTransaction.where(user_id: @balance.user_id, created_at: @balance.period_started_at..)
    charges = in_period.charge
    refunds = in_period.refund.where(project_item_id: charges.select(:project_item_id))
    -(charges.sum_of_changes + refunds.sum_of_changes)
  end

  def days_until_renewal
    return if @balance.period_ends_at.nil?

    [((@balance.period_ends_at - Time.current) / 1.day).ceil, 0].max
  end
end
