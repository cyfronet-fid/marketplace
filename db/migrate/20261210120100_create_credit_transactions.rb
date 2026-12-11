# frozen_string_literal: true

# One recorded change to a user's Credit balance (#3915). A row is never
# edited or deleted, so it has no updated_at.
class CreateCreditTransactions < ActiveRecord::Migration[7.2]
  def change
    create_table :credit_transactions do |t|
      # The index on user_id and created_at below covers the lookups by user.
      t.references :user, null: false, foreign_key: true, index: false
      t.string :kind, null: false
      t.integer :automatic_change, null: false, default: 0
      t.integer :added_change, null: false, default: 0
      # Both kinds of Credits together, after the change.
      t.integer :balance_after, null: false
      t.datetime :created_at, null: false
    end

    add_index :credit_transactions, %i[user_id created_at]
    add_check_constraint :credit_transactions, "balance_after >= 0", name: "credit_transactions_balance_after_not_negative"
  end
end
