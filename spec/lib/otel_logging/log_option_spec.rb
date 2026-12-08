# frozen_string_literal: true

require "rails_helper"
require_relative "../../../lib/otel_logging/log_option"

RSpec.describe OtelLogging::LogOption do
  let(:log_option) { described_class.new(env, local: local) }

  context "when the environment is not local and RAILS_LOG_TO_STDOUT has no value" do
    let(:local) { false }
    let(:env) { {} }

    it "selects the Grafana option" do
      expect(log_option).to be_grafana
    end

    it "uses JSON entries" do
      expect(log_option).to be_json
    end
  end

  context "when the environment is not local and RAILS_LOG_TO_STDOUT is empty" do
    let(:local) { false }
    let(:env) { { "RAILS_LOG_TO_STDOUT" => "" } }

    it "selects the Grafana option" do
      expect(log_option).to be_grafana
    end

    it "uses JSON entries" do
      expect(log_option).to be_json
    end
  end

  context "when the environment is not local and RAILS_LOG_TO_STDOUT is true" do
    let(:local) { false }
    let(:env) { { "RAILS_LOG_TO_STDOUT" => "true" } }

    it "selects the Grafana option" do
      expect(log_option).to be_grafana
    end

    it "uses JSON entries" do
      expect(log_option).to be_json
    end
  end

  context "when the environment is not local and RAILS_LOG_TO_STDOUT is false" do
    let(:local) { false }
    let(:env) { { "RAILS_LOG_TO_STDOUT" => "false" } }

    it "selects the file option" do
      expect(log_option).not_to be_grafana
    end

    it "uses JSON entries" do
      expect(log_option).to be_json
    end
  end

  context "when the environment is local and RAILS_LOG_TO_STDOUT has no value" do
    let(:local) { true }
    let(:env) { {} }

    it "selects the file option" do
      expect(log_option).not_to be_grafana
    end

    it "does not use JSON entries" do
      expect(log_option).not_to be_json
    end
  end

  context "when the environment is local and RAILS_LOG_TO_STDOUT is empty" do
    let(:local) { true }
    let(:env) { { "RAILS_LOG_TO_STDOUT" => "" } }

    it "selects the file option" do
      expect(log_option).not_to be_grafana
    end

    it "does not use JSON entries" do
      expect(log_option).not_to be_json
    end
  end

  context "when the environment is local and RAILS_LOG_TO_STDOUT is true" do
    let(:local) { true }
    let(:env) { { "RAILS_LOG_TO_STDOUT" => "true" } }

    it "selects the Grafana option" do
      expect(log_option).to be_grafana
    end

    it "uses JSON entries" do
      expect(log_option).to be_json
    end
  end

  context "when the environment is local and RAILS_LOG_TO_STDOUT is false" do
    let(:local) { true }
    let(:env) { { "RAILS_LOG_TO_STDOUT" => "false" } }

    it "selects the file option" do
      expect(log_option).not_to be_grafana
    end

    it "does not use JSON entries" do
      expect(log_option).not_to be_json
    end
  end
end
