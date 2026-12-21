# frozen_string_literal: true

module Frontend
  # Rack middleware that sends the files of Frontend::NodeAssets. A request for
  # a different file goes to the application.
  class NodeAssetsServer
    def initialize(app, assets)
      @app = app
      @assets = assets
      @files = Rack::Files.new(assets.directory&.to_s)
    end

    def call(env)
      name = requested_name(env)
      return @app.call(env) unless name

      status, headers, body = @files.call(env.merge(Rack::PATH_INFO => "/#{Rack::Utils.escape_path(name)}"))
      # The digest is from boot, but Rack reads the live mount. Even versioned
      # URLs must revalidate if the file changes before the next restart.
      cache_control = status >= 400 ? "no-store" : "no-cache"
      [status, headers.merge("cache-control" => cache_control), body]
    end

    private

    def requested_name(env)
      path = env[Rack::PATH_INFO].to_s
      return unless path.start_with?(NodeAssets::PREFIX)

      name = Rack::Utils.unescape_path(path.delete_prefix(NodeAssets::PREFIX)).force_encoding(Encoding::UTF_8)
      name if name.valid_encoding? && @assets.include?(name)
    end
  end
end
