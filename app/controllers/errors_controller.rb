# frozen_string_literal: true

# The error pages. In production the controller is also the exceptions
# application (config.exceptions_app), thus an action must not raise. If an
# action raises, Rails writes the error and the backtrace to stderr as text
# lines, not as log entries.
class ErrorsController < ApplicationController
  # The grant writes to the database, which may be the cause of the error.
  skip_before_action :grant_credits

  def not_found
    respond_with_page(:not_found)
  end

  def unprocessable
    respond_with_page(:unprocessable_content)
  end

  def internal_server_error
    respond_with_page(:internal_server_error)
  end

  private

  # The pages have HTML templates only. A request for a different format gets
  # the status without a body.
  def respond_with_page(status)
    respond_to do |format|
      format.html
      format.any { head status }
    end
  end
end
