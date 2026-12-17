# frozen_string_literal: true

# The Credit price of an Offer (#3920): the fixed number of Credits one Order
# of the Offer costs. Empty means the Offer costs no Credits.
class AddCreditPriceToOffers < ActiveRecord::Migration[7.2]
  def change
    add_column :offers, :credit_price, :integer
  end
end
