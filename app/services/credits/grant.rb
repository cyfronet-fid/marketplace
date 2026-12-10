# frozen_string_literal: true

# Starts a user's first Credit period with the Automatic credits, on their
# first signed-in page view. Later calls change nothing: renewal happens when
# the balance is next used. Added credits a coordinator gave before are kept.
class Credits::Grant < ApplicationService
  def initialize(user, configuration: Mp::Application.config.credits)
    super()
    @user = user
    @configuration = configuration
  end

  def call
    # Every page view asks; only the first one takes the lock.
    return if CreditBalance.where(user: @user).where.not(period_started_at: nil).exists?

    # The unique index on user_id settles simultaneous first page views.
    balance = CreditBalance.create_or_find_by!(user: @user)
    balance.with_lock { grant(balance) if balance.period_started_at.nil? }
  end

  private

  def grant(balance)
    now = Time.current
    balance.update!(
      automatic_amount: @configuration.grant_amount,
      period_started_at: now,
      period_ends_at: now + @configuration.period
    )
    CreditTransaction.create!(
      user: @user,
      kind: :grant,
      automatic_change: @configuration.grant_amount,
      balance_after: balance.total
    )
  end
end
