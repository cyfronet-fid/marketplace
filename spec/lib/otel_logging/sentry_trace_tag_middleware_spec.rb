# frozen_string_literal: true

require "rails_helper"
require_relative "../../../lib/otel_logging/sentry_trace_tag_middleware"

RSpec.describe OtelLogging::SentryTraceTagMiddleware do
  let(:middleware) { described_class.new(OtelLogging::SentryTraceTag.new) }
  let(:job_instance) { Ams::SubscribeAllJob.new }
  let(:job) do
    { "jid" => "b4a577edbccf1d805744efa9", "class" => "Ams::SubscribeAllJob", "queue" => "ams_subscriber" }
  end
  let(:runs) { [] }
  let(:span) do
    OpenTelemetry::Trace.non_recording_span(
      OpenTelemetry::Trace::SpanContext.new(
        trace_id: ["0af7651916cd43dd8448eb211c80319c"].pack("H*"),
        span_id: ["b7ad6b7169203331"].pack("H*")
      )
    )
  end

  describe "#call" do
    context "with an active span" do
      before do
        allow(Sentry).to receive(:set_tags)
        OpenTelemetry::Trace.with_span(span) { middleware.call(job_instance, job, job["queue"]) { runs << :job } }
      end

      it "sets the tag on the Sentry scope" do
        expect(Sentry).to have_received(:set_tags).with({ otel_trace_id: "0af7651916cd43dd8448eb211c80319c" })
      end

      it "runs the job" do
        expect(runs).to eq([:job])
      end
    end

    context "without an active span" do
      before do
        allow(Sentry).to receive(:set_tags)
        middleware.call(job_instance, job, job["queue"]) { runs << :job }
      end

      it "sets no tag on the Sentry scope" do
        expect(Sentry).to have_received(:set_tags).with({})
      end

      it "runs the job" do
        expect(runs).to eq([:job])
      end
    end
  end
end
