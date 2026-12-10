# frozen_string_literal: true

# One recorded change to a Credit balance; never edited or deleted.
class CreditTransaction < ApplicationRecord
  belongs_to :user

  enum :kind,
       { grant: "grant", expiry: "expiry", charge: "charge", refund: "refund", adjustment: "adjustment" },
       validate: true

  # Both kinds of Credits together, as #change counts them.
  def self.sum_of_changes
    sum("automatic_change + added_change")
  end

  def readonly?
    persisted? || super
  end

  def change
    automatic_change + added_change
  end
end
