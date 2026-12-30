# frozen_string_literal: true

# An error answer of /web_api as problem details (RFC 9457). WebApi::ProblemSerializer
# gives it its shape; WebApi::BaseController#render_problem sends it.
#
#   WebApi::Problem.for(:not_found, detail: "The record does not exist.")
#
# A class body, not a Data.define block: a constant assigned in the block would
# belong to the enclosing scope, not to the class.
class WebApi::Problem < Data.define(:type, :status, :title, :detail, :errors) # rubocop:disable Style/DataInheritance
  TYPE_PREFIX = "/web_api/problems/"

  # Every problem type of /web_api, with its HTTP status and English title. The
  # frontend branches on the type, so the strings follow the Backoffice API
  # Contract (spec/contracts/backoffice.openapi.yaml).
  REGISTRY = {
    malformed_request: { status: 400, title: "The request is not correct" },
    unauthenticated: { status: 401, title: "No session" },
    forbidden: { status: 403, title: "Not permitted" },
    not_found: { status: 404, title: "No record" },
    invalid_csrf_token: { status: 422, title: "The CSRF token is not valid" },
    internal_error: { status: 500, title: "Error in the server" }
  }.freeze

  # One field of the request body that has an error: a JSON Pointer (RFC 6901)
  # to the field, a code from the contract and an English detail for a log.
  FieldError = Data.define(:pointer, :code, :detail)

  def self.for(key, detail: nil, errors: [])
    entry = REGISTRY.fetch(key) { raise ArgumentError, "unknown problem: #{key.inspect}" }
    new(type: "#{TYPE_PREFIX}#{key}", detail: detail, errors: errors, **entry)
  end

  def initialize(type:, status:, title:, detail: nil, errors: [])
    super
  end
end
