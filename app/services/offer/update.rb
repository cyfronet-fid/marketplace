# frozen_string_literal: true

class Offer::Update < Offer::ApplicationService
  def initialize(offer, params)
    super(offer)
    @params = params
  end

  def call
    public_before = @offer.published?
    availability_notification =
      @params["limited_availability"] && @offer.availability_count.zero? && @params["availability_count"].to_i.positive?
    effective_params = @offer.parent_service.offers.published.size == 1 ? @params : @params.merge(default: false)

    if effective_params["primary_oms_id"] && OMS.find(effective_params["primary_oms_id"])&.custom_params.blank?
      effective_params["oms_params"] = {}
    end
    # An invalid offer keeps its errors for the form and changes nothing else.
    @offer.assign_attributes(effective_params)
    clear_credit_price_it_cant_have
    return false unless @offer.save

    unbundle! if !@offer.published? && public_before
    notify_watchers if availability_notification
    @offer.parent_service.reindex
    true
  end

  def notify_watchers
    @offer.users.each { |user| OfferMailer.notify_watcher(@offer, user).deliver_later }
    @offer.users.delete_all
  end
end
