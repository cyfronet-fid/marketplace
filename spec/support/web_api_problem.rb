# frozen_string_literal: true

# it_behaves_like "a web_api problem", "not_found", "No record", 404
#
# The answer is problem details (RFC 9457) with the type, title and status the
# contract gives the problem. The literals come from the contract, not from
# WebApi::Problem::REGISTRY, so a drift in the registry fails here too.
RSpec.shared_examples "a web_api problem" do |key, title, status|
  it "answers #{status}" do
    expect(response).to have_http_status(status)
  end

  it "sends application/problem+json, not an HTML page" do
    expect(response.media_type).to eq("application/problem+json")
  end

  it "gives the type, title and status of #{key}" do
    expect(response.parsed_body).to include("type" => "/web_api/problems/#{key}", "title" => title, "status" => status)
  end

  it "is never cached" do
    expect(response.headers["Cache-Control"]).to eq("no-store")
  end
end
