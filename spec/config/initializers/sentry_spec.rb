# frozen_string_literal: true

require "rails_helper"

# The switch of config/initializers/sentry.rb. Each context loads the
# initializer again, with the value of SENTRY_DSN of the context. The methods
# of Sentry are stubs: the examples start no Sentry client.
RSpec.describe Sentry do
  describe "the switch of config/initializers/sentry.rb" do
    context "without SENTRY_DSN" do
      before do
        allow(ENV).to receive(:fetch).and_call_original
        allow(ENV).to receive(:fetch).with("SENTRY_DSN", nil).and_return(nil)
        allow(described_class).to receive(:init)

        load Rails.root.join("config/initializers/sentry.rb").to_s
      end

      it "does not start Sentry" do
        expect(described_class).not_to have_received(:init)
      end
    end

    context "with an empty SENTRY_DSN" do
      before do
        allow(ENV).to receive(:fetch).and_call_original
        allow(ENV).to receive(:fetch).with("SENTRY_DSN", nil).and_return("")
        allow(described_class).to receive(:init)

        load Rails.root.join("config/initializers/sentry.rb").to_s
      end

      it "does not start Sentry" do
        expect(described_class).not_to have_received(:init)
      end
    end

    context "with SENTRY_DSN=false" do
      before do
        allow(ENV).to receive(:fetch).and_call_original
        allow(ENV).to receive(:fetch).with("SENTRY_DSN", nil).and_return("false")
        allow(described_class).to receive(:init)

        load Rails.root.join("config/initializers/sentry.rb").to_s
      end

      it "does not start Sentry" do
        expect(described_class).not_to have_received(:init)
      end
    end

    context "with a DSN in SENTRY_DSN" do
      before do
        allow(ENV).to receive(:fetch).and_call_original
        allow(ENV).to receive(:fetch).with("SENTRY_DSN", nil).and_return("https://key@sentry.example/1")
        allow(described_class).to receive(:init)
        allow(described_class).to receive(:set_tags)
        allow(described_class).to receive(:add_global_event_processor)

        load Rails.root.join("config/initializers/sentry.rb").to_s
      end

      it "starts Sentry" do
        expect(described_class).to have_received(:init)
      end
    end
  end
end
