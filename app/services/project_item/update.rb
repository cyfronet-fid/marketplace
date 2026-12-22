# frozen_string_literal: true

# Updates an Order and refunds its Credits when the update rejects it. The
# refund runs in the transaction of the change to rejected: the emails go out
# after commit, and a refund there could be lost.
class ProjectItem::Update < ApplicationService
  def initialize(project_item, attributes)
    super()
    @project_item = project_item
    @attributes = attributes
  end

  def call
    ProjectItem.transaction do
      next false unless @project_item.update(@attributes)

      Credits::Refund.call(@project_item) if @project_item.saved_change_to_status_type?(to: "rejected")
      true
    end
  end
end
