# frozen_string_literal: true

require "rails_helper"

# The switch of config/initializers/sentry.rb. Each context loads the
# initializer again, with the value of SENTRY_DSN of the context. The methods
# of Sentry are stubs: the examples start no Sentry client. After each
# example the configuration gets the value of the boot again.
RSpec.describe Sentry do
  describe "the switch of config/initializers/sentry.rb" do
    let!(:sentry_enabled_at_boot) { Rails.configuration.sentry_enabled }

    after { Rails.configuration.sentry_enabled = sentry_enabled_at_boot }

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

      it "sets sentry_enabled of the configuration to false" do
        expect(Rails.configuration.sentry_enabled).to be(false)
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

      it "sets sentry_enabled of the configuration to false" do
        expect(Rails.configuration.sentry_enabled).to be(false)
      end
    end

    context "with spaces only in SENTRY_DSN" do
      before do
        allow(ENV).to receive(:fetch).and_call_original
        allow(ENV).to receive(:fetch).with("SENTRY_DSN", nil).and_return("  ")
        allow(described_class).to receive(:init)

        load Rails.root.join("config/initializers/sentry.rb").to_s
      end

      it "does not start Sentry" do
        expect(described_class).not_to have_received(:init)
      end

      it "sets sentry_enabled of the configuration to false" do
        expect(Rails.configuration.sentry_enabled).to be(false)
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

      it "sets sentry_enabled of the configuration to false" do
        expect(Rails.configuration.sentry_enabled).to be(false)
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

      it "sets sentry_enabled of the configuration to true" do
        expect(Rails.configuration.sentry_enabled).to be(true)
      end
    end
  end
end
