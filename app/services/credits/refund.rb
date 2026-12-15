# frozen_string_literal: true

# Returns the Credits a rejected Order cost. Run it in the database
# transaction of the change to rejected, as ProjectItem::Update does: an after-commit
# hook could lose the refund. It runs while Credits are off too, so a user
# never loses Credits paid for an Order that was rejected later.
class Credits::Refund < ApplicationService
  def initialize(project_item, configuration: Mp::Application.config.credits)
    super()
    @project_item = project_item
    @configuration = configuration
  end

  def call
    # Credits for a closed Order paid for a resource that was used, even if
    # the Order was reopened before it was rejected.
    return if @project_item.statuses.closed.exists?

    charge = CreditTransaction.charge.find_by(project_item_id: @project_item.id)
    return if charge.nil?

    # The lock makes simultaneous rejections refund once; the unique index
    # backs it up.
    Credits::LockedBalance.call(@project_item.user, configuration: @configuration) do |balance|
      next if CreditTransaction.refund.exists?(project_item_id: @project_item.id)

      give_back(balance, charge)
    end
  end

  private

  # Added credits always go back as Added credits. Automatic credits go back
  # only to the Credit period they were charged in; those of an ended period
  # would extend Credits that expire.
  def give_back(balance, charge)
    automatic_change = charged_in_current_period?(balance, charge) ? -charge.automatic_change : 0
    added_change = -charge.added_change
    return if automatic_change.zero? && added_change.zero?

    balance.update!(automatic_amount: balance.automatic_amount + automatic_change,
                    added_amount: balance.added_amount + added_change)
    CreditTransaction.create!(user_id: balance.user_id, kind: :refund, automatic_change:, added_change:,
                              balance_after: balance.total, project_item_id: @project_item.id)
  end

  # Credits::LockedBalance has renewed an ended period by now, unless Credits
  # are off; then the period has ended and none is current.
  def charged_in_current_period?(balance, charge)
    balance.period_started_at.present? && !balance.period_ended? && charge.created_at >= balance.period_started_at
  end
end
