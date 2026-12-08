# frozen_string_literal: true

require "rails_helper"
require_relative "../../../lib/otel_logging/log_option"

RSpec.describe OtelLogging::LogOption do
  let(:log_option) { described_class.new(env) }

  context "when RAILS_LOG_FORMAT and RAILS_LOG_TO_STDOUT have no value" do
    let(:env) { {} }

    it "does not use JSON entries" do
      expect(log_option).not_to be_json
    end

    it "selects the file option" do
      expect(log_option).not_to be_stdout
    end
  end

  context "when RAILS_LOG_FORMAT is json" do
    let(:env) { { "RAILS_LOG_FORMAT" => "json" } }

    it "uses JSON entries" do
      expect(log_option).to be_json
    end

    it "selects the file option" do
      expect(log_option).not_to be_stdout
    end
  end

  context "when RAILS_LOG_FORMAT has a different value" do
    let(:env) { { "RAILS_LOG_FORMAT" => "text" } }

    it "does not use JSON entries" do
      expect(log_option).not_to be_json
    end
  end

  context "when RAILS_LOG_FORMAT is empty" do
    let(:env) { { "RAILS_LOG_FORMAT" => "" } }

    it "does not use JSON entries" do
      expect(log_option).not_to be_json
    end
  end

  context "when RAILS_LOG_TO_STDOUT is true" do
    let(:env) { { "RAILS_LOG_TO_STDOUT" => "true" } }

    it "selects the output option" do
      expect(log_option).to be_stdout
    end

    it "does not use JSON entries" do
      expect(log_option).not_to be_json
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

  context "when RAILS_LOG_FORMAT is json and RAILS_LOG_TO_STDOUT is true" do
    let(:env) { { "RAILS_LOG_FORMAT" => "json", "RAILS_LOG_TO_STDOUT" => "true" } }

    it "uses JSON entries" do
      expect(log_option).to be_json
    end

    it "selects the output option" do
      expect(log_option).to be_stdout
    end
  end
end
