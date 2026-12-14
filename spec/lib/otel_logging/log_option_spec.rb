# frozen_string_literal: true

require "rails_helper"
require_relative "../../../lib/otel_logging/log_option"

RSpec.describe OtelLogging::LogOption do
  let(:log_option) { described_class.new(env) }

  context "when RAILS_LOG_TO_STDOUT has no value" do
    let(:env) { {} }

    it "selects the file option" do
      expect(log_option).not_to be_stdout
    end
  end

  context "when RAILS_LOG_TO_STDOUT is true" do
    let(:env) { { "RAILS_LOG_TO_STDOUT" => "true" } }

    it "selects the output option" do
      expect(log_option).to be_stdout
    end
  end

  context "when RAILS_LOG_TO_STDOUT is false" do
    let(:env) { { "RAILS_LOG_TO_STDOUT" => "false" } }

    it "selects the file option" do
      expect(log_option).not_to be_stdout
    end
  end

  context "when RAILS_LOG_TO_STDOUT is empty" do
    let(:env) { { "RAILS_LOG_TO_STDOUT" => "" } }

    it "selects the file option" do
      expect(log_option).not_to be_stdout
    end
  end

  context "when RAILS_LOG_TO_STDOUT has spaces only" do
    let(:env) { { "RAILS_LOG_TO_STDOUT" => "  " } }

    it "selects the file option" do
      expect(log_option).not_to be_stdout
    end
  end
end
