# frozen_string_literal: true

require "rails_helper"
require "opentelemetry/sdk"
require_relative "../../../lib/otel_logging/active_span"

RSpec.describe OtelLogging::ActiveSpan do
  let(:active_span) { described_class.new }
  let(:span) { OpenTelemetry::SDK::Trace::TracerProvider.new.tracer("spec").start_span("GET /services") }

  describe "#add" do
    context "with an active span" do
      before { OpenTelemetry::Trace.with_span(span) { active_span.add({ "user.id" => 42 }) } }

      it "adds the fields as attributes of the span" do
        expect(span.to_span_data.attributes).to eq("user.id" => 42)
      end
    end

    context "with an active span, when a field has no value" do
      before { OpenTelemetry::Trace.with_span(span) { active_span.add({ "user.id" => nil }) } }

      it "adds no attribute to the span" do
        expect(span.to_span_data.attributes.to_h).to eq({})
      end
    end

    context "with an active span, when one field of two has no value" do
      before do
        OpenTelemetry::Trace.with_span(span) { active_span.add({ "user.id" => 42, "exception.type" => nil }) }
      end

      it "adds only the field with a value" do
        expect(span.to_span_data.attributes).to eq("user.id" => 42)
      end
    end

    context "without an active span" do
      subject(:add) { active_span.add({ "user.id" => 42 }) }

      it "does not raise" do
        expect { add }.not_to raise_error
      end
    end
  end
end
