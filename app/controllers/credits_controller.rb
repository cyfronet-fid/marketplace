# frozen_string_literal: true

# "My credits": the signed-in user's Credit balance and history.
class CreditsController < ApplicationController
  before_action :authenticate_user!

  def show
    # ApplicationController#grant_credits creates the balance on this request.
    balance = authorize(CreditBalance.find_by!(user: current_user))
    @overview = Credits::Overview.new(balance)
    @pagy, @transactions = pagy(policy_scope(CreditTransaction).with_order_details.newest_first)
  end
end
