# frozen_string_literal: true

module Frontend
  # Rack middleware that sends the files of Frontend::NodeAssets. A request for
  # a different file goes to the application.
  class NodeAssetsServer
    # The address has the digest of the content.
    IMMUTABLE = "public, max-age=31536000, immutable"
    # An address without a digest, for example from url() in the stylesheet of
    # the node. The browser asks each time if the file is new.
    REVALIDATE = "no-cache"

    def initialize(app, assets)
      @app = app
      @assets = assets
      @files = Rack::Files.new(assets.directory&.to_s)
    end

    def call(env)
      name = requested_name(env)
      return @app.call(env) unless name

      status, headers, body = @files.call(env.merge(Rack::PATH_INFO => "/#{Rack::Utils.escape_path(name)}"))
      [status, headers.merge("cache-control" => cache_control(name, env)), body]
    end

    private

    def requested_name(env)
      path = env[Rack::PATH_INFO].to_s
      return unless path.start_with?(NodeAssets::PREFIX)

      name = Rack::Utils.unescape_path(path.delete_prefix(NodeAssets::PREFIX))
      name if @assets.include?(name)
    end

    def cache_control(name, env)
      digest = Rack::Utils.parse_query(env[Rack::QUERY_STRING])["v"]
      @assets.current?(name, digest) ? IMMUTABLE : REVALIDATE
    end
  end
end
