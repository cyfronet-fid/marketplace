# frozen_string_literal: true

class Backoffice::ApplicationController < ApplicationController
  include BackofficePolicies

  before_action :authenticate_user!
  before_action :backoffice_authorization!

  layout -> { turbo_frame_request? ? "turbo_rails/frame" : "backoffice" }

  private

  def backoffice_authorization!
    authorize :backoffice, :show?
  end
end
