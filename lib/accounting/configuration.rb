# frozen_string_literal: true

module Accounting
  # Every Accounting setting of this Node, read from the ACCOUNTING_* env vars
  # (ADR-0008 D7). config/application.rb builds it once at boot as
  # config.accounting; no other code reads ACCOUNTING_*.
  #
  # config/application.rb requires this file before autoloading exists, so
  # lib/accounting is outside Zeitwerk.
  class Configuration
    # Raised at boot when Accounting is enabled with malformed settings.
    class Error < StandardError
    end

    # Offer database IDs, as the backoffice shows them.
    OFFER_ID_FORMAT = /\A[1-9]\d*\z/

    def initialize(env)
      @enabled = ActiveModel::Type::Boolean.new.cast(env.fetch("ACCOUNTING_ENABLED", false))
      # Comma-separated; orders for these Offers are auto-approved (see ProjectItem::AutoApprove).
      @offer_ids = env["ACCOUNTING_OFFER_IDS"].to_s.split(",").map(&:strip).compact_blank

      validate! if enabled?
    end

    def enabled?
      @enabled
    end

    # Whether orders for the Offer are accounted and approved automatically (ADR-0008 D8).
    def accounted_offer?(offer)
      enabled? && @offer_ids.include?(offer.id.to_s)
    end

    private

    def validate!
      malformed = @offer_ids.grep_v(OFFER_ID_FORMAT)
      return if malformed.empty?

      raise Error, "ACCOUNTING_OFFER_IDS must list Offer IDs separated by commas, such as 12,34 " \
                   "(got #{malformed.map(&:inspect).join(", ")})"
    end
  end
end
