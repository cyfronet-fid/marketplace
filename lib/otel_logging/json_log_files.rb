# frozen_string_literal: true

module OtelLogging
  # The JSON log files of the application, <environment>.jsonl in the log
  # directory (config/application.rb), for the task log:clear. The task of
  # Rails truncates the .log files only. The selection has the values of the
  # variable LOGS of that task:
  #
  # - "all" selects each .jsonl file of the directory.
  # - A list of environments, for example "test,development", selects the
  #   files of these environments.
  # - Without a selection, the files of all environments apply.
  #
  # The old files of the rotation, for example test.jsonl.0, stay as they are.
  class JsonLogFiles
    ALL = "all"
    EXTENSION = "jsonl"

    def initialize(directory:, environments:, selection: nil)
      @directory = directory
      @environments = environments
      @selection = selection
    end

    # Truncates each selected file to zero bytes.
    def clear
      paths.each { |path| File.truncate(path, 0) }
    end

    private

    def paths
      return Dir[File.join(@directory, "*.#{EXTENSION}")] if @selection == ALL

      names.map { |name| File.join(@directory, "#{name}.#{EXTENSION}") }.select { |path| File.exist?(path) }
    end

    def names
      @selection ? @selection.split(",").map(&:strip) : @environments
    end
  end
end
