require "rails_helper"
require "rantly/rspec_extensions"

RSpec.describe "Rate Limiting Properties", type: :model do
  # Feature: indie-game-store-api, Property 38: Rate Limiting on Login
  # Validates: Requirements 13.7
  describe "Property 38: Rate Limiting on Login" do
    describe "Rack::Attack configuration" do
      it "has login throttle configured with correct limits" do
        # Find the login throttle
        login_throttle = Rack::Attack.throttles["logins/ip"]

        expect(login_throttle).to be_present
        expect(login_throttle.limit).to eq(5)
        expect(login_throttle.period).to eq(15.minutes)
      end

      it "has login email throttle configured" do
        email_throttle = Rack::Attack.throttles["logins/email"]

        expect(email_throttle).to be_present
        expect(email_throttle.limit).to eq(5)
        expect(email_throttle.period).to eq(15.minutes)
      end

      it "has registration throttle configured" do
        registration_throttle = Rack::Attack.throttles["registrations/ip"]

        expect(registration_throttle).to be_present
        expect(registration_throttle.limit).to eq(3)
        expect(registration_throttle.period).to eq(1.hour)
      end

      it "has general API throttle configured" do
        api_throttle = Rack::Attack.throttles["api/ip"]

        expect(api_throttle).to be_present
        expect(api_throttle.limit).to eq(300)
        expect(api_throttle.period).to eq(5.minutes)
      end

      it "has custom throttled responder that returns JSON" do
        expect(Rack::Attack.throttled_responder).to be_present
        expect(Rack::Attack.throttled_responder).to be_a(Proc)
      end

      it "throttled response returns 429 status with proper JSON structure" do
        # Create a mock request with match_data
        mock_request = double("request")
        allow(mock_request).to receive(:env).and_return({
          "rack.attack.match_data" => {
            epoch_time: Time.now.to_i,
            period: 900, # 15 minutes
            limit: 5,
            count: 6
          }
        })

        response = Rack::Attack.throttled_responder.call(mock_request)

        status, headers, body = response

        expect(status).to eq(429)
        expect(headers["Content-Type"]).to eq("application/json")
        expect(headers["Retry-After"]).to be_present

        json_body = JSON.parse(body.first)
        expect(json_body["status"]).to eq(429)
        expect(json_body["error"]).to eq("Too Many Requests")
        expect(json_body["message"]).to include("Rate limit exceeded")
        expect(json_body["retry_after"]).to be_present
      end
    end

    describe "throttle matching" do
      it "matches login POST requests" do
        property_of {
          ip = "192.168.#{Rantly { range(0, 255) }}.#{Rantly { range(1, 254) }}"
          [ ip ]
        }.check(10) do |ip|
          # Create a mock request for login endpoint
          mock_request = double("request")
          allow(mock_request).to receive(:path).and_return("/api/v1/auth/login")
          allow(mock_request).to receive(:post?).and_return(true)
          allow(mock_request).to receive(:ip).and_return(ip)

          # Get the throttle block
          login_throttle = Rack::Attack.throttles["logins/ip"]

          # Execute the block to get the discriminator
          discriminator = login_throttle.block.call(mock_request)

          # Should return the IP for login POST requests
          expect(discriminator).to eq(ip)
        end
      end

      it "does not match non-login requests" do
        mock_request = double("request")
        allow(mock_request).to receive(:path).and_return("/api/v1/games")
        allow(mock_request).to receive(:post?).and_return(true)
        allow(mock_request).to receive(:ip).and_return("192.168.1.1")

        login_throttle = Rack::Attack.throttles["logins/ip"]
        discriminator = login_throttle.block.call(mock_request)

        # Should return nil (no throttling) for non-login endpoints
        expect(discriminator).to be_nil
      end

      it "does not match GET requests to login endpoint" do
        mock_request = double("request")
        allow(mock_request).to receive(:path).and_return("/api/v1/auth/login")
        allow(mock_request).to receive(:post?).and_return(false)
        allow(mock_request).to receive(:ip).and_return("192.168.1.1")

        login_throttle = Rack::Attack.throttles["logins/ip"]
        discriminator = login_throttle.block.call(mock_request)

        # Should return nil for GET requests
        expect(discriminator).to be_nil
      end
    end

    describe "safelist" do
      it "safelists localhost requests" do
        mock_request = double("request")
        allow(mock_request).to receive(:ip).and_return("127.0.0.1")

        safelist = Rack::Attack.safelists["allow from localhost"]
        expect(safelist).to be_present

        result = safelist.block.call(mock_request)
        expect(result).to be true
      end

      it "safelists IPv6 localhost requests" do
        mock_request = double("request")
        allow(mock_request).to receive(:ip).and_return("::1")

        safelist = Rack::Attack.safelists["allow from localhost"]
        result = safelist.block.call(mock_request)

        expect(result).to be true
      end

      it "does not safelist external IPs" do
        property_of {
          Rantly { "#{range(1, 223)}.#{range(0, 255)}.#{range(0, 255)}.#{range(1, 254)}" }
        }.check(10) do |ip|
          # Skip localhost-like IPs
          next if ip.start_with?("127.") || ip == "::1"

          mock_request = double("request")
          allow(mock_request).to receive(:ip).and_return(ip)

          safelist = Rack::Attack.safelists["allow from localhost"]
          result = safelist.block.call(mock_request)

          expect(result).to be_falsey
        end
      end
    end
  end
end
