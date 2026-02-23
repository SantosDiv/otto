module GoogleCalendar
  class SyncService
    Result = Struct.new(:success?, :imported_count, :exported_count, :errors, keyword_init: true)

    def self.call(...)
      new(...).call
    end

    def initialize(psychologist:, api_client: nil)
      @psychologist = psychologist
      @api_client = api_client
    end

    def call
      unless psychologist.google_calendar_connected? && psychologist.google_calendar_refresh_token.present?
        return Result.new(success?: false, imported_count: 0, exported_count: 0, errors: ["Google Calendar não está conectado"])
      end

      imported_count = 0
      exported_count = 0

      Current.set(psychologist:) do
        imported_count = import_events
        exported_count = export_events
      end

      Result.new(success?: true, imported_count:, exported_count:, errors: [])
    rescue StandardError => e
      Result.new(success?: false, imported_count: 0, exported_count: 0, errors: [e.message])
    end

    private

    attr_reader :psychologist, :api_client

    def import_events
      count = 0

      api_client.list_events(time_min: 30.days.ago, time_max: 90.days.from_now).each do |event|
        next if event["status"] == "cancelled"

        starts_at = parse_time(event.dig("start", "dateTime"))
        ends_at = parse_time(event.dig("end", "dateTime"))
        next if starts_at.blank? || ends_at.blank?

        session = psychologist.therapy_sessions.find_or_initialize_by(google_event_id: event.fetch("id"))

        patient = resolve_patient(event)
        session.patient ||= patient || psychologist.patients.order(:created_at).first
        next if session.patient.blank?

        session.assign_attributes(
          starts_at:,
          ends_at:,
          notes: event["description"],
          google_synced_at: Time.current
        )

        count += 1 if session.changed?
        session.save!
      end

      count
    end

    def export_events
      count = 0

      psychologist.therapy_sessions.active.includes(:patient).strict_loading.where("starts_at >= ?", 30.days.ago).find_each do |session|
        payload = build_event_payload(session)

        if session.google_event_id.present?
          api_client.update_event(event_id: session.google_event_id, payload:)
        else
          created = api_client.create_event(payload)
          session.google_event_id = created.fetch("id")
        end

        session.google_synced_at = Time.current
        session.save!
        count += 1
      end

      count
    end

    def build_event_payload(session)
      {
        summary: "Sessão - #{session.patient.name}",
        description: session.notes,
        start: { dateTime: session.starts_at.iso8601 },
        end: { dateTime: session.ends_at.iso8601 },
        extendedProperties: {
          private: {
            therapy_session_id: session.id.to_s,
            patient_id: session.patient_id.to_s
          }
        }
      }
    end

    def resolve_patient(event)
      patient_id = event.dig("extendedProperties", "private", "patient_id")
      return if patient_id.blank?

      psychologist.patients.find_by(id: patient_id)
    end

    def parse_time(value)
      return if value.blank?

      Time.zone.parse(value.to_s)
    rescue ArgumentError
      nil
    end

    def api_client
      @api_client ||= ApiClient.new(psychologist:)
    end
  end
end
