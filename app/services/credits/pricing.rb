# frozen_string_literal: true

# The Credit prices of Offers: which Offers can have one, and what an Order
# of one costs.
module Credits::Pricing
  # Only an Offer of a Service or Datasource ordered through the Marketplace
  # (order required and internal) can have a Credit price. Deployable Service
  # Offers can't: no form edits them.
  def self.priceable?(offer)
    offer.service.present? && offer.orderable?
  end

  # The price an Order of the Offer costs; nil when it costs none. The Offer
  # services clear a price the Offer can't have only on a save with
  # validation, so a draft can still hold one; such a price is neither shown
  # nor charged.
  def self.price(offer)
    offer.credit_price if priceable?(offer)
  end

  # The Credits the Order costs; nil when it costs none, or Credits are off.
  # Bundles aren't charged yet. The order summary shows it.
  def self.order_price(project_item, configuration: Mp::Application.config.credits)
    price(project_item.offer) if configuration.enabled? && !project_item.bundle?
  end
end
