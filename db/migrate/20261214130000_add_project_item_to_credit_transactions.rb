# frozen_string_literal: true

# A charge (#3921) or a refund records the Order it was for. Transactions are
# never deleted, so a charged Order, and its Project, can't be removed either;
# ProjectPolicy already refuses to remove a Project with Orders.
class AddProjectItemToCreditTransactions < ActiveRecord::Migration[7.2]
  def change
    add_reference :credit_transactions, :project_item, foreign_key: true
    add_check_constraint :credit_transactions, "kind NOT IN ('charge', 'refund') OR project_item_id IS NOT NULL",
                         name: "credit_transactions_order_has_project_item"
  end
end
