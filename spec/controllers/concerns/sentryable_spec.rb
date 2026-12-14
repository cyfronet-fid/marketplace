# frozen_string_literal: true

require "rails_helper"

# The concern reads sentry_enabled of the configuration. The spec of
# config/initializers/sentry.rb has the values of SENTRY_DSN that turn the
# switch on and off.
RSpec.describe Sentryable, :backend, type: :controller do
  concern = described_class

  controller(ActionController::Base) do
    include concern

    def index
      head :ok
    end

    def current_user
      User.new(id: 7, uid: "uid-7")
    end
  end

  context "with Sentry off" do
    before do
      allow(Rails.configuration).to receive(:sentry_enabled).and_return(false)
      allow(Sentry).to receive(:set_user)

      get :index
    end

    it "does not give the user to Sentry" do
      expect(Sentry).not_to have_received(:set_user)
    end
  end

  context "with Sentry on" do
    before do
      allow(Rails.configuration).to receive(:sentry_enabled).and_return(true)
      allow(Sentry).to receive(:set_user)

      get :index
    end

    it "gives the user to Sentry" do
      expect(Sentry).to have_received(:set_user).with(id: 7, uid: "uid-7")
    end
  end
end
