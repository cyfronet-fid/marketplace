# frozen_string_literal: true

# Changes a Credit balance and records the change as a CreditTransaction,
# with the balance after it. Every change to a balance goes through here.
# Call it with the balance locked, as Credits::LockedBalance does.
class Credits::BalanceChange < ApplicationService
  # reason and coordinator are for a Credit adjustment; project_item for a
  # charge or a refund.
  def initialize(balance, kind:, automatic_change: 0, added_change: 0, reason: nil, coordinator: nil,
                 project_item: nil)
    super()
    @balance = balance
    @kind = kind
    @automatic_change = automatic_change
    @added_change = added_change
    @details = { reason:, coordinator:, project_item: }
  end

  def call
    @balance.update!(automatic_amount: @balance.automatic_amount + @automatic_change,
                     added_amount: @balance.added_amount + @added_change)
    CreditTransaction.create!(user_id: @balance.user_id, kind: @kind, automatic_change: @automatic_change,
                              added_change: @added_change, balance_after: @balance.total, **@details)
  end
end
