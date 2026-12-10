# frozen_string_literal: true

# A user's Credit balance and history, where a coordinator adds or deducts
# Credits with a Credit adjustment.
class Backoffice::Users::CreditsController < Backoffice::ApplicationController
  # Authorized first, so the answer for a missing user tells no one else which users exist.
  before_action { authorize(CreditBalance) }
  before_action :find_user

  def show
    @adjustment = Credits::AdjustmentForm.new(user: @user, coordinator: current_user)
    load_credits
  end

  def update
    @adjustment = Credits::AdjustmentForm.new(user: @user, coordinator: current_user, **adjustment_params)
    if @adjustment.save
      redirect_to backoffice_user_credits_path(@user), notice: _("The Credit adjustment is saved.")
    else
      load_credits
      render :show, status: :unprocessable_content
    end
  end

  private

  def find_user
    @user = User.find(params[:user_id])
  end

  # A user who hasn't visited since Credits were switched on has no balance
  # yet; the page shows an empty one without creating it.
  def load_credits
    @balance = CreditBalance.find_or_initialize_by(user: @user)
    @overview = Credits::Overview.new(@balance)
    @pagy, @transactions = pagy(@user.credit_transactions.includes(:coordinator).order(created_at: :desc, id: :desc))
  end

  def adjustment_params
    params.fetch(:credit_adjustment, {}).permit(:amount, :reason).to_h.symbolize_keys
  end
end
