# frozen_string_literal: true

module CreditsHelper
  # Orders add their resource here once they can be charged.
  def credit_transaction_description(transaction)
    transaction.grant? ? _("Automatic credits") : transaction.kind.humanize
  end
end
