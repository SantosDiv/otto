require "rails_helper"

RSpec.describe GoogleCalendar::SyncService do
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
      updated_payloads << { event_id: event_id, payload: payload }
      { "id" => event_id }
    end
  end

  it "imports and exports events" do
    psychologist = create(:psychologist, :with_google_calendar)
    patient = create(:patient, psychologist: psychologist)
    create(:therapy_session, psychologist: psychologist, patient: patient)

    events = [
      {
        "id" => "evt-existing",
        "status" => "confirmed",
        "description" => "Evento importado",
        "start" => { "dateTime" => 2.days.from_now.iso8601 },
        "end" => { "dateTime" => (2.days.from_now + 50.minutes).iso8601 },
        "extendedProperties" => { "private" => { "patient_id" => patient.id.to_s } }
      }
    ]

    result = described_class.call(psychologist: psychologist, api_client: FakeApiClient.new(events: events))

    expect(result.success?).to be(true)
    expect(result.imported_count).to be >= 1
    expect(result.exported_count).to be >= 1
  end

  it "returns failure for disconnected calendar" do
    psychologist = create(:psychologist)

    result = described_class.call(psychologist: psychologist, api_client: FakeApiClient.new(events: []))

    expect(result.success?).to be(false)
    expect(result.errors).to include("Google Calendar não está conectado")
  end
end
