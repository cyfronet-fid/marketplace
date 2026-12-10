# frozen_string_literal: true

# A Credit adjustment (#3919) records why a coordinator changed the balance
# and who did. Transactions are never edited, so the account of a coordinator
# who made one can't be removed, as for a user with Credit transactions.
class AddAdjustmentDetailsToCreditTransactions < ActiveRecord::Migration[7.2]
  def change
    add_column :credit_transactions, :reason, :text
    add_reference :credit_transactions, :coordinator, foreign_key: { to_table: :users }
    add_check_constraint :credit_transactions, "kind <> 'adjustment' OR (reason IS NOT NULL AND reason <> '')",
                         name: "credit_transactions_adjustment_has_reason"
  end
end
