# frozen_string_literal: true

module Accounting
  # Every Accounting setting of this Node, read from the ACCOUNTING_* env vars
  # (ADR-0008 D7). config/application.rb builds it once at boot as
  # config.accounting; no other code reads ACCOUNTING_*.
  #
  # config/application.rb requires this file before autoloading exists, so
  # lib/accounting is outside Zeitwerk; the rest of the Accounting namespace
  # (app/services/accounting) is autoloaded as usual.
  class Configuration
    # Raised at boot when Accounting is enabled with incomplete or malformed settings.
    class Error < StandardError
    end

    # Offer database IDs, as the backoffice shows them.
    OFFER_ID_FORMAT = /\A[1-9]\d*\z/

    REQUIRED_SETTINGS = {
      api_url: "ACCOUNTING_API_URL",
      token_url: "ACCOUNTING_TOKEN_URL",
      client_id: "ACCOUNTING_CLIENT_ID",
      client_secret: "ACCOUNTING_CLIENT_SECRET",
      project_id: "ACCOUNTING_PROJECT_ID",
      installation_id: "ACCOUNTING_INSTALLATION_ID",
      metric_definition_id: "ACCOUNTING_METRIC_DEFINITION_ID"
    }.freeze

    # api_url: the Accounting API, such as https://api.devel.acc.argo.grnet.gr/.
    # token_url: the token endpoint of the EOSC Core Proxy realm.
    # client_id, client_secret: the Marketplace's service account in that realm.
    # project_id: the Accounting Project (beyond for the MVP).
    # installation_id: the Installation shared by every accounted order (D3).
    # metric_definition_id: the CPU-hours Metric Definition (hpc.cpu_consumption).
    attr_reader(*REQUIRED_SETTINGS.keys)

    def initialize(env)
      @enabled = ActiveModel::Type::Boolean.new.cast(env.fetch("ACCOUNTING_ENABLED", false))
      # Comma-separated; orders for these Offers are auto-approved (see ProjectItem::AutoApprove).
      @offer_ids = env["ACCOUNTING_OFFER_IDS"].to_s.split(",").map(&:strip).compact_blank
      REQUIRED_SETTINGS.each { |name, variable| instance_variable_set(:"@#{name}", env[variable].presence&.strip) }
      # Requests are made relative to it, so its path is kept.
      @api_url = "#{@api_url.chomp("/")}/" if @api_url.present?

      validate! if enabled?
    end

    def enabled?
      @enabled
    end

    # The Offers whose orders are accounted, as database IDs.
    def offer_ids
      @offer_ids.map(&:to_i)
    end

    # Whether orders for the Offer are accounted and approved automatically (ADR-0008 D8).
    def accounted_offer?(offer)
      enabled? && offer_ids.include?(offer.id)
    end

    # The client secret never leaves the server: not in a console, a log or an error report.
    def inspect
      settings = REQUIRED_SETTINGS.keys.excluding(:client_secret).map { |name| "#{name}=#{public_send(name).inspect}" }
      "#<#{self.class.name} enabled=#{enabled?} offer_ids=#{offer_ids.inspect} #{settings.join(" ")} " \
        "client_secret=#{client_secret ? "[FILTERED]" : "nil"}>"
    end

    private

    def validate!
      REQUIRED_SETTINGS.each do |name, variable|
        raise Error, "#{variable} is required when ACCOUNTING_ENABLED is true" if public_send(name).blank?
      end
      validate_url!(api_url, "ACCOUNTING_API_URL")
      validate_url!(token_url, "ACCOUNTING_TOKEN_URL")
      validate_offer_ids!
    end

    def validate_url!(url, variable)
      uri = parse_url(url)
      return if uri.is_a?(URI::HTTP) && uri.host.present?

      raise Error, "#{variable} must be an absolute http(s) URL (got #{url.inspect})"
    end

    def parse_url(url)
      URI.parse(url)
    rescue URI::InvalidURIError
      nil
    end

    def validate_offer_ids!
      malformed = @offer_ids.grep_v(OFFER_ID_FORMAT)
      return if malformed.empty?

      raise Error, "ACCOUNTING_OFFER_IDS must list Offer IDs separated by commas, such as 12,34 " \
                   "(got #{malformed.map(&:inspect).join(", ")})"
    end
  end
end
