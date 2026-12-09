# frozen_string_literal: true

module Sentryable
  extend ActiveSupport::Concern

  included { before_action :set_sentry_context, if: :sentry_enabled? }

  private

  def set_sentry_context
    Sentry.set_user(id: current_user.id, uid: current_user.uid) if current_user
  end

  # The same switch as config/initializers/sentry.rb: without the variable,
  # with an empty value or with false, Sentry is off.
  def sentry_enabled?
    ActiveModel::Type::Boolean.new.cast(ENV.fetch("SENTRY_DSN", nil))
  end
end
