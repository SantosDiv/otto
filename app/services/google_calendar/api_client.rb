require "json"
require "net/http"
require "uri"

module GoogleCalendar
  class ApiClient
    BASE_URL = "https://www.googleapis.com/calendar/v3".freeze

    def initialize(psychologist:, oauth_client: OauthClient.new)
      @psychologist = psychologist
      @oauth_client = oauth_client
    end

    def list_events(time_min:, time_max:)
      ensure_valid_access_token!

      query = URI.encode_www_form(
        timeMin: time_min.iso8601,
        timeMax: time_max.iso8601,
        singleEvents: true,
        orderBy: "startTime",
        maxResults: 250
      )

      response = request(:get, "/calendars/#{calendar_id}/events?#{query}")
      response.fetch("items", [])
    end

    def create_event(payload)
      ensure_valid_access_token!
      request(:post, "/calendars/#{calendar_id}/events", payload)
    end

    def update_event(event_id:, payload:)
      ensure_valid_access_token!
      request(:patch, "/calendars/#{calendar_id}/events/#{event_id}", payload)
    end

    private

    attr_reader :psychologist, :oauth_client

    def ensure_valid_access_token!
      return if psychologist.google_calendar_access_token.present? && token_valid?
      raise "Google Calendar refresh token ausente" if psychologist.google_calendar_refresh_token.blank?

      token_payload = oauth_client.refresh_access_token(refresh_token: psychologist.google_calendar_refresh_token)
      psychologist.update!(
        google_calendar_access_token: token_payload.fetch("access_token"),
        google_calendar_token_expires_at: Time.current + token_payload.fetch("expires_in", 3600).to_i.seconds,
        google_calendar_connected: true
      )
    end

    def token_valid?
      expires_at = psychologist.google_calendar_token_expires_at
      expires_at.present? && expires_at > 1.minute.from_now
    end

    def request(method, path, payload = nil)
      uri = URI("#{BASE_URL}#{path}")
      request = build_request(method, uri, payload)

      response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
        http.request(request)
      end

      parsed = JSON.parse(response.body.presence || "{}")
      raise "Google Calendar API error: #{parsed.inspect}" unless response.is_a?(Net::HTTPSuccess)

      parsed
    end

    def build_request(method, uri, payload)
      request_class = case method
      when :get then Net::HTTP::Get
      when :post then Net::HTTP::Post
      when :patch then Net::HTTP::Patch
      else
        raise ArgumentError, "Método HTTP não suportado: #{method}"
      end

      request = request_class.new(uri)
      request["Authorization"] = "Bearer #{psychologist.google_calendar_access_token}"
      request["Content-Type"] = "application/json"
      request.body = JSON.generate(payload) if payload.present?
      request
    end

    def calendar_id
      psychologist.google_calendar_id.presence || "primary"
    end
  end
end
