# frozen_string_literal: true

# Finds the users whose Credits a coordinator manages, by email.
class Backoffice::CreditsController < Backoffice::ApplicationController
  def index
    authorize(CreditBalance)
    @email = params[:email].to_s.strip
    @users = @email.present? ? User.with_email(@email).order(:last_name, :first_name, :id) : User.none
  end
end
