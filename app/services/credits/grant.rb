# frozen_string_literal: true

# Runs on every signed-in request. The first one starts the user's Credit
# period with the Automatic credits, keeping Added credits a coordinator gave
# before; Credits::LockedBalance renews the balance on a signed-in request
# after the period ends.
class Credits::Grant < ApplicationService
  def initialize(user, configuration: Mp::Application.config.credits)
    super()
    @user = user
    @configuration = configuration
  end

  def call
    # Every signed-in request asks; only one in a period that hasn't started or
    # has ended takes the lock.
    return if CreditBalance.in_running_period.exists?(user: @user)

    Credits::LockedBalance.call(@user, configuration: @configuration) do |balance|
      Credits::PeriodStart.call(balance, Time.current, configuration: @configuration) if balance.period_started_at.nil?
    end
  end
end
