# frozen_string_literal: true

module CreditsHelper
  # Orders add their resource here once they can be charged.
  def credit_transaction_description(transaction)
    case transaction.kind
    when "grant" then _("Automatic credits")
    when "expiry" then _("Expired Automatic credits")
    else transaction.kind.humanize
    end
  end
end
