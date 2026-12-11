# frozen_string_literal: true

# Starts a Credit period at the given time with a new set of Automatic
# credits, and records the grant. Call it with the balance locked, as
# Credits::LockedBalance does.
class Credits::PeriodStart < ApplicationService
  def initialize(balance, started_at, configuration:)
    super()
    @balance = balance
    @started_at = started_at
    @configuration = configuration
  end

  def call
    @balance.update!(
      automatic_amount: @configuration.grant_amount,
      period_started_at: @started_at,
      period_ends_at: @started_at + @configuration.period
    )
    CreditTransaction.create!(
      user_id: @balance.user_id,
      kind: :grant,
      automatic_change: @configuration.grant_amount,
      balance_after: @balance.total
    )
  end
end
