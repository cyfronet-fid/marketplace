# frozen_string_literal: true

module Accounting
  # The Accounting System API (ADR-0008), modelled on Bos::Client. Every
  # request carries the bearer token of Accounting::Token. With Accounting
  # disabled it sends nothing.
  class Client
    # A failed request: an HTTP error or a timeout.
    class Error < StandardError
    end

    OPEN_TIMEOUT = 10
    READ_TIMEOUT = 30

    def initialize(configuration: Mp::Application.config.accounting)
      @configuration = configuration
      @token = Accounting::Token.new(configuration:)
    end

    # Stores one usage record (a Metric) under the Installation and returns it as Accounting does.
    def create_metric(installation_id, payload)
      post("accounting-system/installations/#{ERB::Util.url_encode(installation_id)}/metrics", payload)
    end

    private

    def post(path, body)
      unless @configuration.enabled?
        Rails.logger.warn("[Accounting] Nothing sent to #{path}: ACCOUNTING_ENABLED is not true")
        return
      end

      connection.post(path, body.to_json, "Authorization" => "Bearer #{@token.access_token}").body
    rescue Faraday::Error => e
      raise Error, "Accounting POST #{path} failed: #{e.message}, body: #{e.response_body}"
    end

    def connection
      @connection ||=
        Faraday.new(@configuration.api_url) do |conn|
          conn.response :raise_error
          conn.response :json, content_type: /\bjson$/
          conn.headers["Content-Type"] = "application/json"
          conn.headers["Accept"] = "application/json"
          conn.options.open_timeout = OPEN_TIMEOUT
          conn.options.timeout = READ_TIMEOUT
        end
    end
  end
end
