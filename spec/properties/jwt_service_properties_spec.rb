require 'rails_helper'
require 'rantly/rspec_extensions'

RSpec.describe "JwtService Properties", type: :service do
  # Feature: indie-game-store-api, Property 12: JWT Payload Completeness
  # Validates: Requirements 5.1
  describe "Property 12: JWT Payload Completeness" do
    it "includes user_id, role, and exp in every generated JWT" do
      property_of {
        user_id = Rantly { range(1, 1000000) }
        role = Rantly { choose('gamer', 'developer', 'admin') }
        [ user_id, role ]
      }.check(100) do |user_id, role|
        # Generate JWT token
        token = JwtService.encode(user_id, role)

        # Token should be a non-empty string
        expect(token).to be_a(String)
        expect(token).not_to be_empty

        # Decode the token
        payload = JwtService.decode(token)

        # Payload must contain user_id
        expect(payload).to have_key(:user_id)
        expect(payload[:user_id]).to eq(user_id)

        # Payload must contain role
        expect(payload).to have_key(:role)
        expect(payload[:role]).to eq(role)

        # Payload must contain exp (expiration)
        expect(payload).to have_key(:exp)
        expect(payload[:exp]).to be_a(Integer)
        expect(payload[:exp]).to be > Time.current.to_i
      end
    end
  end

  # Feature: indie-game-store-api, Property 13: JWT Signature Verification
  # Validates: Requirements 5.2
  describe "Property 13: JWT Signature Verification" do
    it "verifies JWT signature and rejects tampered tokens" do
      property_of {
        user_id = Rantly { range(1, 1000000) }
        role = Rantly { choose('gamer', 'developer', 'admin') }
        [ user_id, role ]
      }.check(100) do |user_id, role|
        # Generate valid JWT token
        token = JwtService.encode(user_id, role)

        # Valid token should decode successfully
        payload = JwtService.decode(token)
        expect(payload[:user_id]).to eq(user_id)
        expect(payload[:role]).to eq(role)

        # Tamper with the token by modifying a character
        # JWT format is: header.payload.signature
        parts = token.split('.')
        if parts.length == 3 && parts[1].length > 0
          # Modify the payload part
          tampered_payload = parts[1].chars
          tampered_payload[0] = tampered_payload[0] == 'a' ? 'b' : 'a'
          tampered_token = [ parts[0], tampered_payload.join, parts[2] ].join('.')

          # Tampered token should raise an error
          expect {
            JwtService.decode(tampered_token)
          }.to raise_error(JwtService::AuthenticationError, /Invalid token/)
        end

        # Token with wrong signature should fail
        wrong_signature_token = [ parts[0], parts[1], 'wrong_signature' ].join('.')
        expect {
          JwtService.decode(wrong_signature_token)
        }.to raise_error(JwtService::AuthenticationError, /Invalid token/)
      end
    end
  end
end
