# frozen_string_literal: true

# The base of every controller under /web_api, the JSON API of the React
# backoffice (ADR-0013).
#
# It inherits from ActionController::Base, not ApplicationController, so the
# HTML before-actions do not run: a /web_api request does not clear the welcome
# popup, grant Credits or load the root categories.
class WebApi::BaseController < ActionController::Base # rubocop:disable Rails/ApplicationController
  include Sentryable
  include Pundit::Authorization
  include BackofficePolicies

  # A cached answer could give one User the session or data of another.
  before_action :no_store
  # The frontend sends the token of GET /web_api/session in the X-CSRF-Token
  # header. Declared before the login check, so a save with an expired session
  # gets 422 first and, after the frontend reloads the session, 401.
  protect_from_forgery with: :exception
  before_action :require_session

  # Fail closed: an action that forgets to authorize raises instead of answering.
  after_action :verify_authorized
  after_action :verify_policy_scoped, if: -> { action_name == "index" }

  # Declared first, so the handlers below win for their exceptions. A missed
  # authorize (verify_authorized) ends here too: 500 in production.
  rescue_from StandardError, with: :render_internal_error

  rescue_from ActionDispatch::Http::Parameters::ParseError do
    render_problem(:malformed_request, detail: "The body of the request is not valid JSON.")
  end

  rescue_from ActionController::ParameterMissing do |exception|
    render_problem(:malformed_request, detail: "The parameter #{exception.param} is absent.")
  end

  rescue_from ActiveRecord::RecordNotFound do
    render_problem(:not_found, detail: "The record does not exist, or the user cannot see the record.")
  end

  rescue_from ActionController::InvalidAuthenticityToken do
    render_problem(:invalid_csrf_token, detail: "The X-CSRF-Token header is absent or wrong.")
  end

  rescue_from Pundit::NotAuthorizedError do
    render_problem(:forbidden, detail: "The user cannot do this action.")
  end

  private

  # Devise's authenticate_user! redirects to Check-in through its failure app;
  # the frontend needs a problem instead.
  def require_session
    render_problem(:unauthenticated, detail: "The request has no valid session.") unless user_signed_in?
  end

  # Development and test show the real error; production reports it to Sentry,
  # with the User context of Sentryable, and answers a problem.
  def render_internal_error(exception)
    raise exception if Rails.env.local?

    Sentry.capture_exception(exception)
    render_problem(:internal_error, detail: "The server cannot complete the request.")
  end

  def render_problem(key, detail: nil, errors: [])
    problem = WebApi::Problem.for(key, detail: detail, errors: errors)
    discard_rendered_answer if performed?
    render json: WebApi::ProblemSerializer.new(problem).serialize,
           status: problem.status,
           content_type: "application/problem+json"
  end

  # An after-action (verify_authorized) fails once the action has rendered, so
  # the problem must replace that answer. `self.response_body = nil` empties the
  # body but leaves performed? true (ActionController::Metal#response_body=).
  def discard_rendered_answer
    response.reset_body!
    @_response_body = nil
  end
end
