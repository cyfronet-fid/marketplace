# frozen_string_literal: true

module CreditsHelper
  def credit_amount(count)
    n_("%{count} Credit", "%{count} Credits", count) % { count: count }
  end

  # What an Order of the bundle costs in total; nil when it costs no Credits.
  def bundle_credit_price(bundle)
    Credits::Pricing.total(bundle.all_offers)
  end

  # A charge or a refund shows its Order's resource; the history adds the Offer.
  def credit_transaction_description(transaction)
    resource = transaction.resource_name
    case transaction.kind
    when "charge" then resource
    when "refund" then _("Refund for %{resource}") % { resource: }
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
