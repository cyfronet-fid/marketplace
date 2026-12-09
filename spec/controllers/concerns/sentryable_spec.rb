# frozen_string_literal: true

require "rails_helper"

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

  context "without SENTRY_DSN" do
    before do
      allow(ENV).to receive(:fetch).and_call_original
      allow(ENV).to receive(:fetch).with("SENTRY_DSN", nil).and_return(nil)
      allow(Sentry).to receive(:set_user)

      get :index
    end

    it "does not give the user to Sentry" do
      expect(Sentry).not_to have_received(:set_user)
    end
  end

  context "with an empty SENTRY_DSN" do
    before do
      allow(ENV).to receive(:fetch).and_call_original
      allow(ENV).to receive(:fetch).with("SENTRY_DSN", nil).and_return("")
      allow(Sentry).to receive(:set_user)

      get :index
    end

    it "does not give the user to Sentry" do
      expect(Sentry).not_to have_received(:set_user)
    end
  end

  context "with SENTRY_DSN=false" do
    before do
      allow(ENV).to receive(:fetch).and_call_original
      allow(ENV).to receive(:fetch).with("SENTRY_DSN", nil).and_return("false")
      allow(Sentry).to receive(:set_user)

      get :index
    end

    it "does not give the user to Sentry" do
      expect(Sentry).not_to have_received(:set_user)
    end
  end

  context "with a DSN in SENTRY_DSN" do
    before do
      allow(ENV).to receive(:fetch).and_call_original
      allow(ENV).to receive(:fetch).with("SENTRY_DSN", nil).and_return("https://key@sentry.example/1")
      allow(Sentry).to receive(:set_user)

      get :index
    end

    it "gives the user to Sentry" do
      expect(Sentry).to have_received(:set_user).with(id: 7, uid: "uid-7")
    end
  end
end
