# frozen_string_literal: true

# An Order is refunded at most once (#3923), even if it is reopened and
# rejected again.
class AddOneRefundPerOrderIndexToCreditTransactions < ActiveRecord::Migration[7.2]
  def change
    add_index :credit_transactions, :project_item_id, unique: true, where: "kind = 'refund'",
                                                      name: "index_credit_transactions_one_refund_per_order"
  end
end
