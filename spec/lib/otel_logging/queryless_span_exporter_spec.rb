# frozen_string_literal: true

require "rails_helper"
require "opentelemetry/sdk"
require_relative "../../../lib/otel_logging/queryless_span_exporter"

RSpec.describe OtelLogging::QuerylessSpanExporter do
  let(:queryless_span_exporter) { described_class.new(exporter) }
  let(:exporter) { instance_double(OpenTelemetry::SDK::Trace::Export::SpanExporter) }
  let(:success) { OpenTelemetry::SDK::Trace::Export::SUCCESS }
  let(:span_data) do
    OpenTelemetry::SDK::Trace::SpanData.new("GET /services", :server).tap { |data| data.attributes = attributes }
  end

  describe "#export" do
    context "when a span has the attribute url.query" do
      let(:attributes) { { "url.path" => "/services", "url.query" => "code=secret" }.freeze }

      before do
        allow(exporter).to receive(:export).and_return(success)
        queryless_span_exporter.export([span_data], timeout: 5)
      end

      it "gives the span without the query to the exporter" do
        expect(exporter).to have_received(:export).with(
          [have_attributes(attributes: { "url.path" => "/services" })],
          timeout: 5
        )
      end

      it "keeps the other fields of the span" do
        expect(exporter).to have_received(:export).with(
          [have_attributes(name: "GET /services", kind: :server)],
          timeout: 5
        )
      end

      it "does not change the span of the SDK" do
        expect(span_data.attributes).to eq("url.path" => "/services", "url.query" => "code=secret")
      end
    end

    context "when a span has the attribute http.target with a query" do
      let(:attributes) { { "http.method" => "GET", "http.target" => "/services?code=secret" }.freeze }

      before do
        allow(exporter).to receive(:export).and_return(success)
        queryless_span_exporter.export([span_data], timeout: 5)
      end

      it "gives the span with the path only to the exporter" do
        expect(exporter).to have_received(:export).with(
          [have_attributes(attributes: { "http.method" => "GET", "http.target" => "/services" })],
          timeout: 5
        )
      end
    end

    context "when a span has the attribute http.target without a query" do
      let(:attributes) { { "http.method" => "GET", "http.target" => "/services" }.freeze }

      before do
        allow(exporter).to receive(:export).and_return(success)
        queryless_span_exporter.export([span_data], timeout: 5)
      end

      it "gives the span with the same attributes to the exporter" do
        expect(exporter).to have_received(:export).with(
          [have_attributes(attributes: { "http.method" => "GET", "http.target" => "/services" })],
          timeout: 5
        )
      end
    end

    context "when a span has no query attribute" do
      let(:attributes) { { "messaging.system" => "sidekiq" }.freeze }

      before do
        allow(exporter).to receive(:export).and_return(success)
        queryless_span_exporter.export([span_data], timeout: 5)
      end

      it "gives the same span to the exporter" do
        expect(exporter).to have_received(:export).with([equal(span_data)], timeout: 5)
      end
    end

    context "when a span has no attributes" do
      let(:attributes) { nil }

      before do
        allow(exporter).to receive(:export).and_return(success)
        queryless_span_exporter.export([span_data], timeout: 5)
      end

      it "gives the same span to the exporter" do
        expect(exporter).to have_received(:export).with([equal(span_data)], timeout: 5)
      end
    end

    context "when the exporter gives a result" do
      subject(:result) { queryless_span_exporter.export([span_data]) }

      let(:attributes) { { "url.query" => "code=secret" }.freeze }

      before { allow(exporter).to receive(:export).and_return(success) }

      it { is_expected.to eq(success) }
    end
  end

  describe "#force_flush" do
    before do
      allow(exporter).to receive(:force_flush).and_return(success)
      queryless_span_exporter.force_flush(timeout: 5)
    end

    it "calls the exporter with the timeout" do
      expect(exporter).to have_received(:force_flush).with(timeout: 5)
    end
  end

  describe "#shutdown" do
    before do
      allow(exporter).to receive(:shutdown).and_return(success)
      queryless_span_exporter.shutdown(timeout: 5)
    end

    it "calls the exporter with the timeout" do
      expect(exporter).to have_received(:shutdown).with(timeout: 5)
    end
  end
end
