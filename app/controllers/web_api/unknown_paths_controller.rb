# frozen_string_literal: true

# The catch-all route of /web_api: an unknown path gets the not_found problem,
# so the frontend never meets an HTML error page. Nothing changes state here, so
# neither the CSRF token nor the login is checked.
class WebApi::UnknownPathsController < WebApi::BaseController
  skip_forgery_protection
  skip_before_action :require_session
  skip_after_action :verify_authorized

  def show
    render_problem(:not_found, detail: "No endpoint answers this path.")
  end
end
