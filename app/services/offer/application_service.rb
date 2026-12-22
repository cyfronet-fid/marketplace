# frozen_string_literal: true

class Offer::ApplicationService < ApplicationService
  def initialize(offer)
    super()
    @offer = offer
    @service = @offer.parent_service
    @bundles = @offer.bundles.to_a
    @main_bundles = @offer.main_bundles.to_a
  end

  private

  # Only an Offer that can be charged for keeps a Credit price. Drafts save
  # without validation, thus they can still hold one; Credits::Pricing.price
  # hides it.
  def clear_credit_price_it_cant_have
    @offer.credit_price = nil unless Credits::Pricing.priceable?(@offer)
  end

  # The one remaining published offer takes the order type of the service. The offer has been removed by then,
  # thus an invalid remaining offer doesn't fail the removal: the problem is only logged.
  def update_remaining_offer
    return unless @service.offers.published.size == 1

    remaining_offer = @service.offers.published.last
    return if Offer::Update.call(remaining_offer, { order_type: @service&.order_type })

    # The full messages of this application leave the attribute out, thus the reason names the attribute.
    reason = remaining_offer.errors.map { |error| "#{error.attribute} #{error.message}" }.to_sentence
    Rails.logger.warn("Offer #{remaining_offer.id} not updated after an offer removal: #{reason}")
  end

  def unbundle!
    @main_bundles.each { |bundle| Bundle::Unpublish.call(bundle) }
    @bundles.each do |bundle|
      Bundle::Update.call(
        bundle,
        { offer_ids: bundle.offer_ids.to_a.reject { |o| o == @offer.id } }.stringify_keys,
        external_update: true
      )
    end
  end
end
