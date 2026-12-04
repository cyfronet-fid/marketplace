# frozen_string_literal: true

require "rails_helper"
require_relative "../../../lib/otel_logging/sentry_trace_tag"

RSpec.describe OtelLogging::SentryTraceTag do
  let(:sentry_trace_tag) { described_class.new }
  let(:span) { OpenTelemetry::Trace.non_recording_span(span_context) }
  let(:span_context) do
    OpenTelemetry::Trace::SpanContext.new(
      trace_id: ["0af7651916cd43dd8448eb211c80319c"].pack("H*"),
      span_id: ["b7ad6b7169203331"].pack("H*")
    )
  end
  let(:configuration) { Sentry::Configuration.new }

  describe "#to_h" do
    context "with an active span" do
      subject(:tags) { OpenTelemetry::Trace.with_span(span) { sentry_trace_tag.to_h } }

      it { is_expected.to eq(otel_trace_id: "0af7651916cd43dd8448eb211c80319c") }
    end

    context "without an active span" do
      subject(:tags) { sentry_trace_tag.to_h }

      it { is_expected.to eq({}) }
    end
  end

  describe "#call" do
    context "with an active span" do
      subject(:processed) { OpenTelemetry::Trace.with_span(span) { sentry_trace_tag.call(event, {}) } }

      let(:event) { Sentry::ErrorEvent.new(configuration: configuration).tap { |event| event.tags = { variant: "pl" } } }

      it "gives the same event" do
        expect(processed).to equal(event)
      end

      it "adds the tag to the tags of the event" do
        expect(processed.tags).to eq(variant: "pl", otel_trace_id: "0af7651916cd43dd8448eb211c80319c")
      end
    end

    context "without an active span" do
      subject(:processed) { sentry_trace_tag.call(event, {}) }

      let(:event) { Sentry::ErrorEvent.new(configuration: configuration).tap { |event| event.tags = { variant: "pl" } } }

      it "gives the same event" do
        expect(processed).to equal(event)
      end

      it "keeps the tags of the event" do
        expect(processed.tags).to eq(variant: "pl")
      end
    end

    context "without an active span, when the event has the tag from the Sentry scope" do
      subject(:processed) { sentry_trace_tag.call(event, {}) }

      let(:event) do
        Sentry::ErrorEvent
          .new(configuration: configuration)
          .tap { |event| event.tags = { otel_trace_id: "0af7651916cd43dd8448eb211c80319c" } }
      end

      it "keeps the tag" do
        expect(processed.tags).to eq(otel_trace_id: "0af7651916cd43dd8448eb211c80319c")
      end
    end

    context "with an active span, when the event has no tags" do
      subject(:processed) { OpenTelemetry::Trace.with_span(span) { sentry_trace_tag.call(event, {}) } }

      let(:event) { Sentry::LogEvent.new(configuration: configuration, level: :info, body: "A log entry") }

      it "gives the same event" do
        expect(processed).to equal(event)
      end
    end
  end
end
