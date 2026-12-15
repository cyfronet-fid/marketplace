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

  # A period starts with no Automatic credits: the first has none yet, and
  # Credits::Renewal expires those of the period before.
  def call
    @balance.update!(period_started_at: @started_at, period_ends_at: @started_at + @configuration.period)
    Credits::BalanceChange.call(@balance, kind: :grant, automatic_change: @configuration.grant_amount)
  end
end
