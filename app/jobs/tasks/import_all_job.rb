# frozen_string_literal: true

require "rake"

module Tasks
  class ImportAllJob < ApplicationJob
    queue_as :imports

    # A new run starts every few minutes, so retries must be low
    sidekiq_options retry: 2

    def perform
      # Rake runs a task once per process; clear the registry so that every
      # run in the long-lived Sidekiq worker imports, not only the first.
      Rake::Task.clear
      Rails.application.load_tasks
      Rake::Task["import:all"].invoke
    end
  end
end
