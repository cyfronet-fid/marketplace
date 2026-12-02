# frozen_string_literal: true

require "rails_helper"
require_relative "../../../lib/otel_logging/tracing"

RSpec.describe OtelLogging::Tracing do
  describe ".enabled?" do
    it "is off without the endpoint" do
      expect(described_class.enabled?({})).to be(false)
    end

    it "is off for a blank endpoint" do
      expect(described_class.enabled?({ "OTEL_EXPORTER_OTLP_ENDPOINT" => "  " })).to be(false)
    end

    it "is on when the endpoint is set" do
      expect(described_class.enabled?({ "OTEL_EXPORTER_OTLP_ENDPOINT" => "http://192.168.10.15:4318" })).to be(true)
    end
  end

  describe ".configure" do
    it "loads nothing and returns false without the endpoint" do
      expect(described_class.configure({}, service_name: "web")).to be(false)
    end
  end
end
