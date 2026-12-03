# frozen_string_literal: true

module Accounting
  # A bearer token for the Accounting API, from the EOSC Core Proxy realm with
  # the client-credentials grant of the Marketplace's service account
  # (ADR-0008). Modelled on Importers::ClientCredentialsToken, but configured
  # from Accounting::Configuration. One instance keeps its token until it
  # expires.
  class Token
    # A failed token request: an HTTP error, a timeout, or a response without a token.
    class RequestError < StandardError
    end

    OPEN_TIMEOUT = 10
    READ_TIMEOUT = 30
    # Renewed this long before it expires, so it doesn't expire in flight.
    EXPIRY_MARGIN = 30.seconds

    def initialize(configuration: Mp::Application.config.accounting)
      @configuration = configuration
    end

    def access_token
      request_token if @expires_at.nil? || Time.current >= @expires_at
      @access_token
    end

    private

    def request_token
      body = connection.post(
        @configuration.token_url,
        grant_type: "client_credentials",
        client_id: @configuration.client_id,
        client_secret: @configuration.client_secret
      ).body
      unless body.is_a?(Hash) && body["access_token"].present?
        raise RequestError, "Accounting token response has no access_token"
      end

      @access_token = body["access_token"]
      @expires_at = Time.current + body["expires_in"].to_i.seconds - EXPIRY_MARGIN
    rescue Faraday::Error => e
      raise RequestError, "Accounting token request failed: #{e.message}"
    end

    def connection
      @connection ||=
        Faraday.new do |conn|
          conn.request :url_encoded
          conn.response :raise_error
          conn.response :json, content_type: /\bjson$/
          conn.options.open_timeout = OPEN_TIMEOUT
          conn.options.timeout = READ_TIMEOUT
        end
    end
  end
end
