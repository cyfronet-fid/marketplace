# frozen_string_literal: true

require "rails_helper"
require "opentelemetry/sdk"
require_relative "../../../lib/otel_logging/messageless_sql_span_exporter"

RSpec.describe OtelLogging::MessagelessSqlSpanExporter do
  let(:messageless_sql_span_exporter) { described_class.new(exporter) }
  let(:exporter) { instance_double(OpenTelemetry::SDK::Trace::Export::SpanExporter) }
  let(:span_data) do
    OpenTelemetry::SDK::Trace::SpanData
      .new("INSERT marketplace", :client)
      .tap do |data|
        data.instrumentation_scope = scope
        data.events = events
      end
  end

  describe "#export" do
    context "when an SQL span has an exception event" do
      let(:scope) { OpenTelemetry::SDK::InstrumentationScope.new("OpenTelemetry::Instrumentation::PG", "0.37.1") }
      let(:events) do
        [
          OpenTelemetry::SDK::Trace::Event.new(
            "exception",
            {
              "exception.type" => "PG::Error",
              "exception.message" => "ERROR: duplicate key value\nDETAIL: Key (uid)=(secret) already exists.",
              "exception.stacktrace" => "app/models/user.rb:1: ERROR: duplicate key value (PG::Error)"
            }.freeze,
            1
          ),
          OpenTelemetry::SDK::Trace::Event.new("retry", { "attempt" => 2 }.freeze, 2)
        ].freeze
      end

      before do
        allow(exporter).to receive(:export).and_return(OpenTelemetry::SDK::Trace::Export::SUCCESS)
        messageless_sql_span_exporter.export([span_data], timeout: 5)
      end

      it "gives the exception event with the class of the exception only to the exporter" do
        expect(exporter).to have_received(:export).with(
          [have_attributes(events: [have_attributes(attributes: { "exception.type" => "PG::Error" }), anything])],
          timeout: 5
        )
      end

      it "keeps the name and the time of the exception event" do
        expect(exporter).to have_received(:export).with(
          [have_attributes(events: [have_attributes(name: "exception", timestamp: 1), anything])],
          timeout: 5
        )
      end

      it "keeps the other events of the span" do
        expect(exporter).to have_received(:export).with(
          [have_attributes(events: [anything, equal(events.last)])],
          timeout: 5
        )
      end

      it "keeps the other fields of the span" do
        expect(exporter).to have_received(:export).with(
          [have_attributes(name: "INSERT marketplace", kind: :client, instrumentation_scope: scope)],
          timeout: 5
        )
      end

      it "does not change the span of the SDK" do
        expect(span_data.events).to equal(events)
      end

      it "does not change the event of the SDK" do
        expect(events.first.attributes.keys).to eq(%w[exception.type exception.message exception.stacktrace])
      end
    end

    context "when an SQL span has an exception event without attributes" do
      let(:scope) { OpenTelemetry::SDK::InstrumentationScope.new("OpenTelemetry::Instrumentation::PG", "0.37.1") }
      let(:events) { [OpenTelemetry::SDK::Trace::Event.new("exception", nil, 1)].freeze }

      before do
        allow(exporter).to receive(:export).and_return(OpenTelemetry::SDK::Trace::Export::SUCCESS)
        messageless_sql_span_exporter.export([span_data], timeout: 5)
      end

      it "gives the exception event without attributes to the exporter" do
        expect(exporter).to have_received(:export).with(
          [have_attributes(events: [have_attributes(name: "exception", attributes: {})])],
          timeout: 5
        )
      end
    end

    context "when an SQL span has no exception event" do
      let(:scope) { OpenTelemetry::SDK::InstrumentationScope.new("OpenTelemetry::Instrumentation::PG", "0.37.1") }
      let(:events) { [OpenTelemetry::SDK::Trace::Event.new("retry", { "attempt" => 2 }.freeze, 2)].freeze }

      before do
        allow(exporter).to receive(:export).and_return(OpenTelemetry::SDK::Trace::Export::SUCCESS)
        messageless_sql_span_exporter.export([span_data], timeout: 5)
      end

      it "gives the same span to the exporter" do
        expect(exporter).to have_received(:export).with([equal(span_data)], timeout: 5)
      end
    end

    context "when an SQL span has no events" do
      let(:scope) { OpenTelemetry::SDK::InstrumentationScope.new("OpenTelemetry::Instrumentation::PG", "0.37.1") }
      let(:events) { nil }

      before do
        allow(exporter).to receive(:export).and_return(OpenTelemetry::SDK::Trace::Export::SUCCESS)
        messageless_sql_span_exporter.export([span_data], timeout: 5)
      end

      it "gives the same span to the exporter" do
        expect(exporter).to have_received(:export).with([equal(span_data)], timeout: 5)
      end
    end

    context "when the span of an HTTP request has an exception event" do
      let(:span_data) do
        OpenTelemetry::SDK::Trace::SpanData
          .new("ServicesController#show", :server)
          .tap do |data|
            data.instrumentation_scope =
              OpenTelemetry::SDK::InstrumentationScope.new("OpenTelemetry::Instrumentation::Rack", "0.32.0")
            data.events = events
          end
      end
      let(:events) { [OpenTelemetry::SDK::Trace::Event.new("exception", attributes, 1)].freeze }
      let(:attributes) do
        {
          "exception.type" => "RuntimeError",
          "exception.message" => "The request failed",
          "exception.stacktrace" => "app/controllers/services_controller.rb:1: The request failed (RuntimeError)"
        }.freeze
      end

      before do
        allow(exporter).to receive(:export).and_return(OpenTelemetry::SDK::Trace::Export::SUCCESS)
        messageless_sql_span_exporter.export([span_data], timeout: 5)
      end

      it "gives the same span to the exporter" do
        expect(exporter).to have_received(:export).with([equal(span_data)], timeout: 5)
      end

      it "keeps the class, the message and the stack trace of the exception" do
        expect(exporter).to have_received(:export).with(
          [have_attributes(events: [have_attributes(attributes: attributes)])],
          timeout: 5
        )
      end
    end

    context "when the span of a Sidekiq job has an exception event" do
      let(:span_data) do
        OpenTelemetry::SDK::Trace::SpanData
          .new("Ess::UpdateJob process", :consumer)
          .tap do |data|
            data.instrumentation_scope =
              OpenTelemetry::SDK::InstrumentationScope.new("OpenTelemetry::Instrumentation::Sidekiq", "0.29.0")
            data.events = events
          end
      end
      let(:events) { [OpenTelemetry::SDK::Trace::Event.new("exception", attributes, 1)].freeze }
      let(:attributes) do
        {
          "exception.type" => "RuntimeError",
          "exception.message" => "The job failed",
          "exception.stacktrace" => "app/jobs/ess/update_job.rb:1: The job failed (RuntimeError)"
        }.freeze
      end

      before do
        allow(exporter).to receive(:export).and_return(OpenTelemetry::SDK::Trace::Export::SUCCESS)
        messageless_sql_span_exporter.export([span_data], timeout: 5)
      end

      it "gives the same span to the exporter" do
        expect(exporter).to have_received(:export).with([equal(span_data)], timeout: 5)
      end

      it "keeps the class, the message and the stack trace of the exception" do
        expect(exporter).to have_received(:export).with(
          [have_attributes(events: [have_attributes(attributes: attributes)])],
          timeout: 5
        )
      end
    end

    context "when a span has no instrumentation scope" do
      let(:scope) { nil }
      let(:events) do
        [
          OpenTelemetry::SDK::Trace::Event.new(
            "exception",
            { "exception.type" => "RuntimeError", "exception.message" => "The request failed" }.freeze,
            1
          )
        ].freeze
      end

      before do
        allow(exporter).to receive(:export).and_return(OpenTelemetry::SDK::Trace::Export::SUCCESS)
        messageless_sql_span_exporter.export([span_data], timeout: 5)
      end

      it "gives the same span to the exporter" do
        expect(exporter).to have_received(:export).with([equal(span_data)], timeout: 5)
      end
    end

    context "when the exporter gives a result" do
      subject(:result) { messageless_sql_span_exporter.export([span_data]) }

      let(:scope) { OpenTelemetry::SDK::InstrumentationScope.new("OpenTelemetry::Instrumentation::PG", "0.37.1") }
      let(:events) { nil }

      before { allow(exporter).to receive(:export).and_return(OpenTelemetry::SDK::Trace::Export::SUCCESS) }

      it { is_expected.to eq(OpenTelemetry::SDK::Trace::Export::SUCCESS) }
    end
  end

  describe "#force_flush" do
    before do
      allow(exporter).to receive(:force_flush).and_return(OpenTelemetry::SDK::Trace::Export::SUCCESS)
      messageless_sql_span_exporter.force_flush(timeout: 5)
    end

    it "calls the exporter with the timeout" do
      expect(exporter).to have_received(:force_flush).with(timeout: 5)
    end
  end

  describe "#shutdown" do
    before do
      allow(exporter).to receive(:shutdown).and_return(OpenTelemetry::SDK::Trace::Export::SUCCESS)
      messageless_sql_span_exporter.shutdown(timeout: 5)
    end

    it "calls the exporter with the timeout" do
      expect(exporter).to have_received(:shutdown).with(timeout: 5)
    end
  end
end
