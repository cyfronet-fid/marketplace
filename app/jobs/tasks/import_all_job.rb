# frozen_string_literal: true

require "rake"

module Tasks
  class ImportAllJob < ApplicationJob
    queue_as :imports

    # A new run starts every few minutes, so retries must be low
    sidekiq_options retry: 2

    # The imports queue runs one job at a time; while a run still waits there,
    # another would only pile up behind it when an import outlasts the schedule.
    before_enqueue { throw :abort if Sidekiq::Queue.new("imports").size.positive? }

    def perform
      # import:authorize keeps the token it fetches in ENV, which the worker
      # process outlives; restore it so the next run fetches a fresh token.
      token = ENV.fetch("MP_IMPORT_TOKEN", nil)

      # Rake runs a task once per process; clear the registry so that every
      # run in the long-lived Sidekiq worker imports, not only the first.
      Rake::Task.clear
      Rails.application.load_tasks
      Rake::Task["import:all"].invoke
    ensure
      ENV["MP_IMPORT_TOKEN"] = token
    end
  end
end
