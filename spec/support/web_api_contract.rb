# frozen_string_literal: true

require "openapi_first"

# The Backoffice API Contract, as the pinned copy in spec/contracts. Its paths
# start after the server URL /web_api.
WEB_API_CONTRACT =
  OpenapiFirst.load(Rails.root.join("spec/contracts/backoffice.openapi.yaml").to_s) do |config|
    config.path = ->(request) { request.path.delete_prefix("/web_api") }
  end

# expect(response).to conform_to_the_contract
#
# Passes when the contract defines the request's operation and the response's
# status, and the response's media type, headers and body match the schema.
RSpec::Matchers.define :conform_to_the_contract do
  match do |response|
    rack_response = Rack::Response[response.status, response.headers.to_h, [response.body]]
    @validated = WEB_API_CONTRACT.validate_response(Rack::Request.new(response.request.env), rack_response)
    @validated.valid?
  end

  failure_message do |response|
    "expected #{response.request.request_method} #{response.request.path} (#{response.status}) " \
      "to conform to the contract: #{@validated.error.exception_message}"
  end
end
