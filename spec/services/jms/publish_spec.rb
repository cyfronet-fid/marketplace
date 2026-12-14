# frozen_string_literal: true

require "rails_helper"

RSpec.describe Jms::Publish, :backend do
  let(:logger) { instance_double(ActiveSupport::BroadcastLogger, info: nil, warn: nil, close: nil) }
  let(:publisher) { instance_double(Jms::Publisher, publish: nil, close: nil) }

  describe "#call" do
    context "when the publisher is off" do
      before do
        allow(Mp::Application.config).to receive(:mp_stomp_publisher_enabled).and_return(false)
        allow(Jms::Publisher).to receive(:new).and_return(publisher)
        described_class.new({ foo: "bar" }, logger: logger).call
      end

      it "writes the entry with the logger" do
        expect(logger).to have_received(:info).with(/\APublisher disabled, ignoring message: /)
      end

      it "does not connect to the message broker" do
        expect(Jms::Publisher).not_to have_received(:new)
      end

      it "does not close the logger" do
        expect(logger).not_to have_received(:close)
      end
    end

    context "when the publisher is on" do
      before do
        allow(Mp::Application.config).to receive(:mp_stomp_publisher_enabled).and_return(true)
        allow(Jms::Publisher).to receive(:new).and_return(publisher)
        described_class.new({ foo: "bar" }, :mp_db_events, logger: logger).call
      end

      it "gives the logger to the publisher" do
        expect(Jms::Publisher).to have_received(:new).with("mp_db_events", anything, anything, anything, anything,
                                                           logger)
      end

      it "publishes the message as JSON" do
        expect(publisher).to have_received(:publish).with('{"foo":"bar"}')
      end

      it "writes the entry of the published message with the logger" do
        expect(logger).to have_received(:info).with('Published message {"foo":"bar"}')
      end

      it "closes the publisher" do
        expect(publisher).to have_received(:close)
      end

      it "does not close the logger" do
        expect(logger).not_to have_received(:close)
      end
    end

    context "without a logger" do
      before do
        allow(Mp::Application.config).to receive(:mp_stomp_publisher_enabled).and_return(false)
        allow(Rails.logger).to receive(:info)
        described_class.new({ foo: "bar" }).call
      end

      it "writes the entry with the Rails logger" do
        expect(Rails.logger).to have_received(:info).with(/\APublisher disabled, ignoring message: /)
      end
    end
  end
end
