# frozen_string_literal: true

# Expires the unspent Automatic credits of an ended Credit period and grants
# a new set; Added credits are kept. Call it with the balance locked, as
# Credits::LockedBalance does.
class Credits::Renewal < ApplicationService
  def initialize(balance, configuration:)
    super()
    @balance = balance
    @configuration = configuration
  end

  def call
    return unless @balance.period_ended?

    expire
    Credits::PeriodStart.call(@balance, next_period_start, configuration: @configuration)
  end

  private

  def expire
    return if @balance.automatic_amount.zero?

    expired = @balance.automatic_amount
    @balance.update!(automatic_amount: 0)
    CreditTransaction.create!(user_id: @balance.user_id, kind: :expiry, automatic_change: -expired,
                              balance_after: @balance.total)
  end

  # Credit periods follow on from the last one, so the new one doesn't depend
  # on when the user returns. Periods missed in between grant nothing.
  def next_period_start
    missed = ((Time.current - @balance.period_ends_at) / @configuration.period.in_seconds).floor
    @balance.period_ends_at + (@configuration.period * missed)
  end
end
