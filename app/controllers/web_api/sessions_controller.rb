# frozen_string_literal: true

# GET /web_api/session: the first call of the React app, with and without a login.
class WebApi::SessionsController < WebApi::BaseController
  # The session is public: it tells the app whether the browser is signed in.
  skip_before_action :require_session
  skip_after_action :verify_authorized

  def show
    presenter = WebApi::SessionPresenter.new(csrf_token: form_authenticity_token)
    render json: WebApi::SessionSerializer.new(presenter).serialize
  end
end
