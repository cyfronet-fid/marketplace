# frozen_string_literal: true

class Message < ApplicationRecord
  include Eventable

  # TODO: probably we should change mediator to coordinator
  enum :author_role, { user: "user", provider: "provider", mediator: "mediator" }, prefix: :role

  enum :scope, { public: "public", internal: "internal", user_direct: "user_direct" }, suffix: true

  belongs_to :author, class_name: "User", optional: true
  belongs_to :messageable, polymorphic: true
  belongs_to :project_item,
             -> { where(messages: { messageable_type: "ProjectItem" }).includes(:messages) },
             foreign_key: "messageable_id",
             optional: true
  belongs_to :project,
             -> { where(messages: { messageable_type: "Project" }).includes(:messages) },
             foreign_key: "messageable_id",
             optional: true
  belongs_to :approval_request,
             -> { where(messages: { messageable_type: "ApprovalRequest" }).includes(:messages) },
             foreign_key: "messageable_id",
             optional: true

  # The joins of .of_omses compare only the id of the messageable.
  # Each condition thus names the type, or a record of another type with the same id matches.
  OMS_CONDITIONS = [
    "messages.messageable_type = 'ProjectItem' AND offers.primary_oms_id IN (:oms_ids)",
    "messages.messageable_type = 'Project' AND offers_project_items.primary_oms_id IN (:oms_ids)"
  ].freeze

  # Messages of ProjectItem OR Project messageables
  # with one of the OMSes inside their respective offers.primary_oms
  scope :of_omses,
        lambda { |oms_ids|
          where(OMS_CONDITIONS.map { |condition| "(#{condition})" }.join(" OR "), oms_ids: oms_ids)
            .left_outer_joins(project_item: :offer, project: { project_items: :offer })
            .distinct
        }

  validates :author_role, presence: true
  validates :author, presence: true, if: :role_user?

  validates :scope, presence: true

  validates :message, presence: true

  before_update :set_edited!

  after_commit :dispatch_create_email, on: :create, if: :dispatch_email?
  after_commit :dispatch_update_email, on: :update, if: %i[dispatch_email? message_previously_changed?]

  def question?
    author == messageable.user
  end

  def eventable_identity
    messageable.eventable_identity.merge({ message_id: id })
  end

  def eventable_attributes
    Set.new(%i[message])
  end

  delegate :eventable_omses, to: :messageable

  private

  def set_edited!
    self.edited = true
  end

  def dispatch_email?
    # pl mails the provider managers through ProviderMailer instead (pl-marketplace #170).
    !role_user? && !internal_scope? && !(Mp::Variant.pl? && messageable_type == "ApprovalRequest")
  end

  def dispatch_create_email
    action = approval_request.presence&.last_action
    MessageMailer.new_message(self, action: action).deliver_later
  end

  def dispatch_update_email
    MessageMailer.message_edited(self).deliver_later
  end
end
