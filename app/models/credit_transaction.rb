# frozen_string_literal: true

# One recorded change to a Credit balance; never edited or deleted.
class CreditTransaction < ApplicationRecord
  belongs_to :user
  # The coordinator who made a Credit adjustment.
  belongs_to :coordinator, class_name: "User", optional: true
  # The Order a charge or a refund was for.
  belongs_to :project_item, optional: true

  enum :kind,
       { grant: "grant", expiry: "expiry", charge: "charge", refund: "refund", adjustment: "adjustment" },
       validate: true

  # What the history shows of the Order of a charge or a refund: its resource,
  # Offer and the Offer's category; nil without an Order.
  delegate :name, to: :service, prefix: :resource, allow_nil: true
  delegate :name, to: :offer, prefix: true, allow_nil: true
  delegate :name, to: :offer_category, prefix: true, allow_nil: true
  # The steps there; callers ask for the names instead of walking them.
  delegate :service, :offer, to: :project_item, allow_nil: true, private: true
  delegate :offer_category, to: :offer, allow_nil: true, private: true

  # Loads what the names above read, for the history.
  scope :with_order_details, -> { includes(project_item: { offer: %i[orderable offer_category] }) }
  # The order of the history. Changes made in the same instant, such as an
  # expiry and the grant after it, keep the order they were made in.
  scope :newest_first, -> { order(created_at: :desc, id: :desc) }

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
