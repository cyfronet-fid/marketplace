# frozen_string_literal: true

# The numbers of the "My credits" cards for one Credit balance.
class Credits::Overview
  def initialize(balance)
    @balance = balance
  end

  def available
    @balance.total
  end

  # Charges minus refunds since the Credit period started.
  def used_in_period
    return 0 if @balance.period_started_at.nil?

    -CreditTransaction
      .where(user_id: @balance.user_id, kind: %i[charge refund])
      .where(created_at: @balance.period_started_at..)
      .sum_of_changes
  end

  def days_until_renewal
    return if @balance.period_ends_at.nil?

    [((@balance.period_ends_at - Time.current) / 1.day).ceil, 0].max
  end
end
