# frozen_string_literal: true

module Ams
  class Subscribe < ApplicationService
    class AcknowledgeError < Ams::Error; end
    class PullError < Ams::Error; end

    def initialize(subscription_name)
      super()

      @subscription_name = subscription_name
    end

    def call
      response = client.pull(subscription_name)
      raise PullError, "Pull failed for #{subscription_name}: #{response.status}" unless response.success?

      messages = get_messages(response)
      Rails.logger.info(
        { "event_name" => "ams.messages.found", "body" => "Found #{messages.size} messages on #{subscription_name}" }
      )

      ack_ids = messages.filter_map { |message| process(message) }
      Rails.logger.info(
        {
          "event_name" => "ams.messages.processed",
          "body" => "Processed #{ack_ids.size} messages from #{subscription_name}"
        }
      )
      return if ack_ids.blank?

      ack_response = client.acknowledge(subscription_name, ack_ids: ack_ids)
      return if ack_response.success?

      raise AcknowledgeError, "Acknowledge failed for #{subscription_name}: #{ack_response.status}"
    end

    private

    attr_reader :subscription_name

    def get_messages(response)
      response.body["receivedMessages"] || []
    end

    def process(message)
      ack_id = message["ackId"]

      decoded_message = Ams::DecodeMessage.call(message["message"])
      result = Ams::ProcessMessage.call(subscription_name, message: decoded_message)

      ack_id if result
    end

    def client
      @client ||= Ams::Client.new
    end
  end
end
