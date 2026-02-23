class ScheduleSessionService
  Result = Struct.new(:success?, :session, :errors, keyword_init: true)

  def self.call(...)
    new(...).call
  end

  def initialize(psychologist:, patient:, starts_at:, duration_minutes:)
    @psychologist = psychologist
    @patient = patient
    @starts_at = starts_at
    @duration_minutes = duration_minutes
  end

  def call
    starts_at_time = normalize_starts_at
    duration = normalize_duration
    errors = validate(starts_at_time, duration)

    return Result.new(success?: false, session: nil, errors:) if errors.any?

    session = {
      psychologist_id: psychologist.id,
      patient_id: patient.id,
      starts_at: starts_at_time,
      ends_at: starts_at_time + duration.minutes,
      duration_minutes: duration
    }

    Result.new(success?: true, session:, errors: [])
  end

  private

  attr_reader :psychologist, :patient, :starts_at, :duration_minutes

  def validate(starts_at_time, duration)
    errors = []

    errors << "psicólogo é obrigatório" if psychologist.blank?
    errors << "paciente é obrigatório" if patient.blank?

    if psychologist.present? && patient.present? && patient.psychologist_id != psychologist.id
      errors << "paciente não pertence ao psicólogo informado"
    end

    errors << "data/hora de início inválida" if starts_at_time.nil?
    errors << "a sessão deve ser agendada no futuro" if starts_at_time.present? && starts_at_time <= Time.zone.now
    errors << "duração deve ser maior que zero" if duration.nil? || duration <= 0

    errors
  end

  def normalize_starts_at
    case starts_at
    when ActiveSupport::TimeWithZone
      starts_at
    when Time
      starts_at.in_time_zone
    else
      Time.zone.parse(starts_at.to_s)
    end
  rescue ArgumentError, TypeError
    nil
  end

  def normalize_duration
    Integer(duration_minutes)
  rescue ArgumentError, TypeError
    nil
  end
end
