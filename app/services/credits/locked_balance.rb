# frozen_string_literal: true

# Every use of a Credit balance passes through here: it locks the user's
# balance, renews it if its Credit period has ended, and yields it to the use,
# such as a charge or a Credit adjustment. There is no scheduled renewal.
class Credits::LockedBalance < ApplicationService
  def initialize(user, configuration: Mp::Application.config.credits, &use)
    super()
    @user = user
    @configuration = configuration
    @use = use
  end

  def call
    # The unique index on user_id settles simultaneous first uses. By id, not
    # user: the failed create would otherwise stay on @user.credit_balance
    # and fail the next save of @user.
    balance = CreditBalance.create_or_find_by!(user_id: @user.id)
    # with_lock reloads the balance, so a use that waited for the lock sees
    # the renewal of the one before it and doesn't renew again.
    balance.with_lock do
      # A refund still uses the balance while Credits are off; nothing renews then.
      Credits::Renewal.call(balance, configuration: @configuration) if @configuration.enabled?
      @use.call(balance)
    end
  end
end
