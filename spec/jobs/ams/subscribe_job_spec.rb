# frozen_string_literal: true

require "rails_helper"
require_relative "../../../lib/otel_logging/json_formatter"
require_relative "../../../lib/otel_logging/job_context"

RSpec.describe Ams::SubscribeJob do
  it "delegates to Ams::Subscribe" do
    allow(Ams::Subscribe).to receive(:call)

    described_class.perform_now("test-service-create")
    expect(Ams::Subscribe).to have_received(:call).with("test-service-create")
  end

  it "enqueues on the ams_subscriber queue" do
    ActiveJob::Base.queue_adapter = :test
    expect { described_class.perform_later("test_service-create") }.to have_enqueued_job.on_queue("ams_subscriber")
  end

  # The logger of the production environment has no ActiveSupport::TaggedLogging
  # (config/application.rb). The default logger of the test environment has
  # the module. A call of Rails.logger.tagged thus passes with the test logger
  # and raises NoMethodError in production, as release 4.8.0 did. These
  # examples run the job with a logger that has the structure of the
  # production logger and read the entries that the job writes.
  describe "with the logger of the production environment" do
    let(:log_output) { StringIO.new }
    let(:production_logger) do
      ActiveSupport::BroadcastLogger.new(
        ActiveSupport::Logger
          .new(log_output)
          .tap do |logger|
            logger.formatter = OtelLogging::JsonFormatter.new(contexts: [OtelLogging::JobContext.new])
          end
      )
    end
    let!(:active_job_logger) { ActiveJob::Base.logger }
    let(:bodies) { log_output.string.lines.map { |line| JSON.parse(line)["body"] } }

    after { ActiveJob::Base.logger = active_job_logger }

    context "when the subscription has no messages" do
      let(:pull_response) do
        { body: { "receivedMessages" => [] }.to_json, headers: { "Content-Type" => "application/json" } }
      end

      before do
        allow(Rails).to receive(:logger).and_return(production_logger)
        ActiveJob::Base.logger = production_logger
        stub_request(
          :post,
          "https://ams.example.com/v1/projects/test/subscriptions/test-service-create:pull"
        ).to_return(pull_response)

        described_class.perform_now("test-service-create")
      end

      it "writes the entry of the found messages" do
        expect(bodies).to include("Found 0 messages on test-service-create")
      end

      it "writes the entry of the processed messages" do
        expect(bodies).to include("Processed 0 messages from test-service-create")
      end

      it "completes the job" do
        expect(bodies).to include(a_string_starting_with("Performed Ams::SubscribeJob"))
      end
    end

    context "when a message is not JSON" do
      let(:pull_response) do
        {
          body: {
            "receivedMessages" => [
              "ackId" => "ack-1", "message" => { "data" => Base64.strict_encode64("not json") }
            ]
          }.to_json,
          headers: {
            "Content-Type" => "application/json"
          }
        }
      end

      before do
        allow(Rails).to receive(:logger).and_return(production_logger)
        ActiveJob::Base.logger = production_logger
        stub_request(
          :post,
          "https://ams.example.com/v1/projects/test/subscriptions/test-catalogue-delete:pull"
        ).to_return(pull_response)
        stub_request(
          :post,
          "https://ams.example.com/v1/projects/test/subscriptions/test-catalogue-delete:acknowledge"
        )

        described_class.perform_now("test-catalogue-delete")
      end

      it "writes the entry of the decode failure" do
        expect(bodies).to include(a_string_starting_with("Failed to decode AMS message:"))
      end

      it "completes the job" do
        expect(bodies).to include(a_string_starting_with("Performed Ams::SubscribeJob"))
      end
    end

    context "when the resource has no job for the create action" do
      let(:pull_response) do
        {
          body: {
            "receivedMessages" => [
              "ackId" => "ack-1", "message" => { "data" => Base64.strict_encode64({ "adapter" => {} }.to_json) }
            ]
          }.to_json,
          headers: {
            "Content-Type" => "application/json"
          }
        }
      end

      before do
        allow(Rails).to receive(:logger).and_return(production_logger)
        ActiveJob::Base.logger = production_logger
        stub_request(
          :post,
          "https://ams.example.com/v1/projects/test/subscriptions/test-adapter-create:pull"
        ).to_return(pull_response)
        stub_request(:post, "https://ams.example.com/v1/projects/test/subscriptions/test-adapter-create:acknowledge")

        described_class.perform_now("test-adapter-create")
      end

      it "writes the entry of the unsupported action" do
        expect(bodies).to include("Unsupported 'create' for resource 'adapter'")
      end

      it "completes the job" do
        expect(bodies).to include(a_string_starting_with("Performed Ams::SubscribeJob"))
      end
    end

    context "when the resource has no job for the delete action" do
      let(:pull_response) do
        {
          body: {
            "receivedMessages" => [
              "ackId" => "ack-1", "message" => { "data" => Base64.strict_encode64({ "id" => "eid-1" }.to_json) }
            ]
          }.to_json,
          headers: {
            "Content-Type" => "application/json"
          }
        }
      end

      before do
        allow(Rails).to receive(:logger).and_return(production_logger)
        ActiveJob::Base.logger = production_logger
        stub_request(
          :post,
          "https://ams.example.com/v1/projects/test/subscriptions/test-catalogue-delete:pull"
        ).to_return(pull_response)
        stub_request(
          :post,
          "https://ams.example.com/v1/projects/test/subscriptions/test-catalogue-delete:acknowledge"
        )

        described_class.perform_now("test-catalogue-delete")
      end

      it "writes the entry of the unsupported action" do
        expect(bodies).to include("Unsupported 'delete' for resource 'catalogue'")
      end

      it "completes the job" do
        expect(bodies).to include(a_string_starting_with("Performed Ams::SubscribeJob"))
      end
    end
  end
end
