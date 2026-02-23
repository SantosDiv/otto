require "json"
require "uri"
require "net/http"

module GoogleCalendar
  class OauthClient
    AUTH_URL = "https://accounts.google.com/o/oauth2/v2/auth".freeze
    TOKEN_URL = "https://oauth2.googleapis.com/token".freeze
    SCOPE = "https://www.googleapis.com/auth/calendar".freeze

    def authorization_url(state:)
      query = {
        client_id: client_id,
        redirect_uri: redirect_uri,
        response_type: "code",
        scope: SCOPE,
        access_type: "offline",
        prompt: "consent",
        include_granted_scopes: "true",
        state:
      }

      "#{AUTH_URL}?#{URI.encode_www_form(query)}"
    end

    def exchange_code(code:)
      post_token_request(
        code:,
        grant_type: "authorization_code",
        redirect_uri:
      )
    end

    def refresh_access_token(refresh_token:)
      post_token_request(
        refresh_token:,
        grant_type: "refresh_token"
      )
    end

    private

    def post_token_request(payload)
      uri = URI(TOKEN_URL)
      request = Net::HTTP::Post.new(uri)
      request["Content-Type"] = "application/x-www-form-urlencoded"
      request.body = URI.encode_www_form(payload.merge(client_id:, client_secret:))

      response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.request(request) }
      parsed = JSON.parse(response.body)

      raise "Google OAuth error: #{parsed.inspect}" unless response.is_a?(Net::HTTPSuccess)

      parsed
    end

    def client_id
      Rails.application.credentials.dig(:google_calendar, :client_id) || ENV["GOOGLE_CALENDAR_CLIENT_ID"]
    end

    def client_secret
      Rails.application.credentials.dig(:google_calendar, :client_secret) || ENV["GOOGLE_CALENDAR_CLIENT_SECRET"]
    end

    def redirect_uri
      Rails.application.credentials.dig(:google_calendar, :redirect_uri) || ENV["GOOGLE_CALENDAR_REDIRECT_URI"]
    end
  end
end
