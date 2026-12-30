# frozen_string_literal: true

require "rails_helper"

# The catch-all route at the end of the /web_api scope.
RSpec.describe "WebApi unknown path" do
  context "with a GET from a browser" do
    before { get "/web_api/backoffice/nothing/here", headers: { "Accept" => "text/html" } }

    it_behaves_like "a web_api problem", "not_found", "No record", 404
  end

  context "with the bare /web_api" do
    before { get "/web_api" }

    it_behaves_like "a web_api problem", "not_found", "No record", 404
  end

  context "with a path that has an extension" do
    before { get "/web_api/nothing.json" }

    it_behaves_like "a web_api problem", "not_found", "No record", 404
  end

  # Nothing changes state on an unknown path, so neither the token nor the login is checked.
  context "with a DELETE, no session and no CSRF token" do
    include_context "with forgery protection on"

    before { delete "/web_api/nothing" }

    it_behaves_like "a web_api problem", "not_found", "No record", 404
  end
end
