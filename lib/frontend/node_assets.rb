# frozen_string_literal: true

require "digest"

module Frontend
  # The assets that a node changes without a build (docs/customization.md):
  # the files in images/ and the file custom.css of the directory of the node.
  #
  # The object reads the list of the files one time at boot. Only these files
  # are public: the other files of the directory, for example the views, are
  # not. The digest in the address changes with the content of the file, thus a
  # browser gets a changed file after a restart.
  class NodeAssets
    PREFIX = "/node/"
    STYLESHEET = "custom.css"
    IMAGES = "images"

    attr_reader :directory

    # directory is nil when the node has no directory.
    def initialize(directory)
      @directory = directory
      @digests = names.index_with { |name| Digest::SHA256.file(directory.join(name)).hexdigest.first(16) }
    end

    # The address of the image with this name, or nil.
    def image_path(name)
      address("#{IMAGES}/#{name}")
    end

    # The address of the stylesheet, or nil.
    def stylesheet_path
      address(STYLESHEET)
    end

    def include?(name)
      @digests.key?(name)
    end

    def current?(name, digest)
      include?(name) && @digests[name] == digest
    end

    private

    def address(name)
      "#{PREFIX}#{ERB::Util.url_encode(name).gsub("%2F", "/")}?v=#{@digests[name]}" if include?(name)
    end

    def names
      return [] if directory.nil?

      [directory.join(STYLESHEET), *directory.glob("#{IMAGES}/**/*")]
        .select(&:file?)
        .map { |file| file.relative_path_from(directory).to_s }
    end
  end
end
