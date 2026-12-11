# frozen_string_literal: true

# A user's Credits (#3915): the Automatic credits of the current Credit period
# and the Added credits a coordinator gave. The period is empty until the
# user's first signed-in page view, since a coordinator can add Credits before.
class CreateCreditBalances < ActiveRecord::Migration[7.2]
  def change
    create_table :credit_balances do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.integer :automatic_amount, null: false, default: 0
      t.integer :added_amount, null: false, default: 0
      t.datetime :period_started_at
      t.datetime :period_ends_at

      t.timestamps
    end

    add_check_constraint :credit_balances, "automatic_amount >= 0", name: "credit_balances_automatic_amount_not_negative"
    add_check_constraint :credit_balances, "added_amount >= 0", name: "credit_balances_added_amount_not_negative"
  end
end
