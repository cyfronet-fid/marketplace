# frozen_string_literal: true

# The Credit prices of Offers: which Offers can have one, and what Orders of
# them cost.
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

  # The Credits Orders of these Offers cost together, such as a bundle's;
  # Offers without a price add nothing. nil when none has a price, or Credits
  # are off.
  def self.total(offers, configuration: Mp::Application.config.credits)
    return unless configuration.enabled?

    prices = offers.filter_map { |offer| price(offer) }
    prices.sum if prices.any?
  end

  # The Credits the Order costs, with the Orders of its bundle; nil when it
  # costs none. The order summary shows it.
  def self.order_price(project_item, configuration: Mp::Application.config.credits)
    total([project_item.offer, *project_item.bundle&.offers], configuration:)
  end
end
