# frozen_string_literal: true

# A coordinator's change to a user's Credit balance, with a reason.
class Credits::Adjustment < ApplicationService
  # Rolls back everything the attempt did.
  class Refused < StandardError; end
  private_constant :Refused

  def initialize(user, amount:, reason:, coordinator:, configuration: Mp::Application.config.credits)
    super()
    @user = user
    @amount = amount
    @reason = reason
    @coordinator = coordinator
    @configuration = configuration
  end

  # false when a deduction is larger than the balance, renewed if its Credit
  # period has ended. A refused deduction changes nothing: the renewal, and the
  # balance of a user who hasn't visited yet, are rolled back with it.
  def call
    CreditBalance.transaction do
      Credits::LockedBalance.call(@user, configuration: @configuration) do |balance|
        raise Refused if -@amount > balance.total

        added_change, automatic_change = split_by_kind(balance)
        balance.update!(added_amount: balance.added_amount + added_change,
                        automatic_amount: balance.automatic_amount + automatic_change)
        CreditTransaction.create!(user_id: balance.user_id, kind: :adjustment, added_change:, automatic_change:,
                                  balance_after: balance.total, reason: @reason, coordinator: @coordinator)
      end
    end
    true
  rescue Refused
    false
  end

  private

  # The changes to the Added and the Automatic credits. Additions become
  # Added credits. Deductions take Added credits first, so correcting a
  # mistaken addition leaves the Automatic credits alone.
  def split_by_kind(balance)
    return [@amount, 0] if @amount.positive?

    from_added = [-@amount, balance.added_amount].min
    [-from_added, @amount + from_added]
  end
end
