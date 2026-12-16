require "spec_helper"

describe Traitify::Middleware::Formatter do
  let(:io){ StringIO.new }
  let(:client){ Traitify.new }
  let(:encoded_auth){ Base64.strict_encode64("super-secret:x") }

  before do
    Traitify.configure do |config|
      config.secret_key = "super-secret"
      config.host = "https://example.com"
      config.version = "v1"
      config.logger = Logger.new(io).tap{ |log| log.level = level }
    end

    stub_request(:post, "https://example.com/v1/profiles?email=jane@example.com")
      .to_return(status: 200, body: "{}", headers: {"Content-type" => "application/json"})

    client.post("/profiles?email=jane@example.com", first_name: "Jane")
  end

  context "when the logger is at info" do
    let(:level){ Logger::INFO }

    it "logs the method, path, and status without the body, params, or auth" do
      expect(io.string).to include("POST: https://example.com/v1/profiles")
      expect(io.string).to include("STATUS: 200")
      expect(io.string).not_to include("Jane")
      expect(io.string).not_to include("jane@example.com")
      expect(io.string).not_to include(encoded_auth)
    end
  end

  context "when the logger is at debug" do
    let(:level){ Logger::DEBUG }

    it "logs the body and params but never the auth header" do
      expect(io.string).to include("Jane")
      expect(io.string).to include("jane@example.com")
      expect(io.string).not_to include(encoded_auth)
    end
  end
end
