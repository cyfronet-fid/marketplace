# frozen_string_literal: true

# "My credits": the signed-in user's Credit balance and history.
class CreditsController < ApplicationController
  before_action :authenticate_user!

  def show
    # ApplicationController#grant_credits creates the balance on this page view.
    balance = authorize(CreditBalance.find_by!(user: current_user))
    @overview = Credits::Overview.new(balance)
    @pagy, @transactions = pagy(policy_scope(CreditTransaction).order(created_at: :desc, id: :desc))
  end
end
