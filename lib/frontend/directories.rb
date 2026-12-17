# frozen_string_literal: true

module Frontend
  # The directories that customize the frontend of the repository
  # (docs/customization.md), the highest priority first:
  #
  # 1. the directory of the node, from CUSTOMIZATION_PATH,
  # 2. the frontend of the variant, customization/<variant>.
  #
  # A file that the two directories do not have comes from the repository. The
  # marketplace variant has no frontend of its own.
  #
  # config/application.rb builds the object one time at boot as
  # config.frontend_directories and requires this file before autoloading.
  # Thus lib/frontend is outside Zeitwerk. The builds of the JavaScript and of
  # the stylesheets use the same order (config/frontend.directories.js).
  class Directories
    # Raised at boot when CUSTOMIZATION_PATH is not a directory.
    class Error < StandardError
    end

    def initialize(node_path:, variant:, root:)
      @node = directory_of_node(node_path)
      @variant = Pathname.new(root).join("customization", variant.to_s)
    end

    def to_a
      [@node, @variant].compact.select(&:directory?).uniq
    end

    # The subdirectories with this name, for a lookup that takes the first match.
    def paths(name)
      to_a.map { |directory| directory.join(name) }.select(&:directory?)
    end

    # The patterns for a loader in which the last loaded file wins.
    def patterns(glob)
      to_a.reverse.map { |directory| directory.join(glob) }
    end

    # The files for a loader in which the last loaded file wins.
    def files(glob)
      patterns(glob).flat_map { |pattern| Pathname.glob(pattern) }
    end

    private

    def directory_of_node(path)
      return if path.blank?

      directory = Pathname.new(path).expand_path
      raise Error, "CUSTOMIZATION_PATH is not a directory: #{directory}" unless directory.directory?

      directory
    end
  end
end
