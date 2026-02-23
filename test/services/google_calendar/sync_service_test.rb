require "test_helper"

class GoogleCalendarSyncServiceTest < ActiveSupport::TestCase
  class FakeApiClient
    attr_reader :created_payloads, :updated_payloads

    def initialize(events:)
      @events = events
      @created_payloads = []
      @updated_payloads = []
    end

    def list_events(time_min:, time_max:)
      @events
    end

    def create_event(payload)
      created_payloads << payload
      { "id" => "evt-created-#{created_payloads.size}" }
    end

    def update_event(event_id:, payload:)
      updated_payloads << { event_id:, payload: }
      { "id" => event_id }
    end
  end

  test "imports and exports events bidirectionally" do
    psychologist = psychologists(:one)
    patient = patients(:one)

    psychologist.update!(
      google_calendar_connected: true,
      google_calendar_refresh_token: "refresh-token",
      google_calendar_access_token: "access-token",
      google_calendar_token_expires_at: 1.hour.from_now,
      google_calendar_id: "primary"
    )

    existing_session = therapy_sessions(:one)

    remote_events = [
      {
        "id" => "evt-existing",
        "status" => "confirmed",
        "description" => "Evento importado",
        "start" => { "dateTime" => 2.days.from_now.iso8601 },
        "end" => { "dateTime" => (2.days.from_now + 50.minutes).iso8601 },
        "extendedProperties" => { "private" => { "patient_id" => patient.id.to_s } }
      }
    ]

    api_client = FakeApiClient.new(events: remote_events)

    result = GoogleCalendar::SyncService.call(psychologist:, api_client:)

    assert result.success?
    assert result.imported_count >= 1
    assert result.exported_count >= 1

    imported = TherapySession.unscoped.find_by!(psychologist_id: psychologist.id, google_event_id: "evt-existing")
    assert_equal patient.id, imported.patient_id

    existing_session.reload
    assert existing_session.google_event_id.present?
    assert api_client.created_payloads.any?
  end

  test "returns failure when calendar is disconnected" do
    result = GoogleCalendar::SyncService.call(psychologist: psychologists(:two), api_client: FakeApiClient.new(events: []))

    assert_not result.success?
    assert_includes result.errors, "Google Calendar não está conectado"
  end
end
