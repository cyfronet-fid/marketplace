# frozen_string_literal: true

# The base of every controller under /web_api, the JSON API of the React
# backoffice (ADR-0013).
#
# It inherits from ActionController::Base, not ApplicationController, so the
# HTML before-actions do not run: a /web_api request does not clear the welcome
# popup, grant Credits or load the root categories.
class WebApi::BaseController < ActionController::Base # rubocop:disable Rails/ApplicationController
  include Sentryable

  # A cached answer could give one User the session or data of another.
  before_action :no_store
end
