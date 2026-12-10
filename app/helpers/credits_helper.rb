# frozen_string_literal: true

module CreditsHelper
  # Orders add their resource here once they can be charged.
  def credit_transaction_description(transaction)
    case transaction.kind
    when "grant" then _("Automatic credits")
    when "expiry" then _("Expired Automatic credits")
    when "adjustment" then _("Credit adjustment")
    else transaction.kind.humanize
    end
  end

  # Who made a Credit adjustment, for coordinators only: users see the reason
  # but not who gave it.
  def credit_adjustment_author(transaction)
    transaction.coordinator&.full_name
  end
end
