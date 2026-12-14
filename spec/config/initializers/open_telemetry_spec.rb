# frozen_string_literal: true

require "rails_helper"
require "opentelemetry/sdk"

# The switch of config/initializers/opentelemetry.rb. Each context loads the
# initializer again, with the value of OTEL_EXPORTER_OTLP_ENDPOINT of the
# context. OpenTelemetry::SDK.configure is a stub: the examples start no
# tracing.
RSpec.describe OpenTelemetry do
  describe "the switch of config/initializers/opentelemetry.rb" do
    context "without OTEL_EXPORTER_OTLP_ENDPOINT" do
      before do
        allow(ENV).to receive(:fetch).and_call_original
        allow(ENV).to receive(:fetch).with("OTEL_EXPORTER_OTLP_ENDPOINT", nil).and_return(nil)
        allow(OpenTelemetry::SDK).to receive(:configure)

        load Rails.root.join("config/initializers/opentelemetry.rb").to_s
      end

      it "does not start the tracing" do
        expect(OpenTelemetry::SDK).not_to have_received(:configure)
      end
    end

    context "with an empty OTEL_EXPORTER_OTLP_ENDPOINT" do
      before do
        allow(ENV).to receive(:fetch).and_call_original
        allow(ENV).to receive(:fetch).with("OTEL_EXPORTER_OTLP_ENDPOINT", nil).and_return("")
        allow(OpenTelemetry::SDK).to receive(:configure)

        load Rails.root.join("config/initializers/opentelemetry.rb").to_s
      end

      it "does not start the tracing" do
        expect(OpenTelemetry::SDK).not_to have_received(:configure)
      end
    end

    context "with spaces only in OTEL_EXPORTER_OTLP_ENDPOINT" do
      before do
        allow(ENV).to receive(:fetch).and_call_original
        allow(ENV).to receive(:fetch).with("OTEL_EXPORTER_OTLP_ENDPOINT", nil).and_return("  ")
        allow(OpenTelemetry::SDK).to receive(:configure)

        load Rails.root.join("config/initializers/opentelemetry.rb").to_s
      end

      it "does not start the tracing" do
        expect(OpenTelemetry::SDK).not_to have_received(:configure)
      end
    end

    context "with OTEL_EXPORTER_OTLP_ENDPOINT=false" do
      before do
        allow(ENV).to receive(:fetch).and_call_original
        allow(ENV).to receive(:fetch).with("OTEL_EXPORTER_OTLP_ENDPOINT", nil).and_return("false")
        allow(OpenTelemetry::SDK).to receive(:configure)

        load Rails.root.join("config/initializers/opentelemetry.rb").to_s
      end

      it "does not start the tracing" do
        expect(OpenTelemetry::SDK).not_to have_received(:configure)
      end
    end

    context "with the address of a collector in OTEL_EXPORTER_OTLP_ENDPOINT" do
      before do
        allow(ENV).to receive(:fetch).and_call_original
        allow(ENV).to receive(:fetch).with("OTEL_EXPORTER_OTLP_ENDPOINT", nil).and_return("http://collector.example:4318")
        allow(OpenTelemetry::SDK).to receive(:configure)

        load Rails.root.join("config/initializers/opentelemetry.rb").to_s
      end

      it "starts the tracing" do
        expect(OpenTelemetry::SDK).to have_received(:configure)
      end
    end
  end
end
