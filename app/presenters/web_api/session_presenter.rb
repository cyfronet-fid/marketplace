# frozen_string_literal: true

# The values of GET /web_api/session: the session of the browser, the Node and
# the login and logout paths. WebApi::SessionSerializer gives them their shape.
class WebApi::SessionPresenter
  attr_reader :csrf_token

  def initialize(csrf_token:)
    @csrf_token = csrf_token
  end

  def authenticated
    false
  end

  def user
    nil
  end

  # Responds to name.
  def node
    Mp::Application.config.node
  end

  def knowledge_hub
    node.knowledge_hub_url
  end

  def privacy_policy
    node.privacy_policy_url
  end

  # The frontend POSTs a form here, with csrf_token as authenticity_token.
  def login_path
    auth_mock? ? routes.users_login_path : routes.user_checkin_omniauth_authorize_path
  end

  # DELETE on this path logs the User out.
  def logout_path
    routes.web_api_session_path
  end

  private

  # config/routes.rb draws the auth mock under the same condition.
  def auth_mock?
    Rails.env.development? && Mp::Application.config.auth_mock
  end

  def routes
    Rails.application.routes.url_helpers
  end
end
