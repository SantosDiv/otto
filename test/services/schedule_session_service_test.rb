require "test_helper"

class ScheduleSessionServiceTest < ActiveSupport::TestCase
  test "returns schedule payload when data is valid" do
    patient = patients(:one)
    psychologist = psychologists(:one)
    starts_at = 2.days.from_now.change(sec: 0)

    result = ScheduleSessionService.call(
      psychologist:,
      patient:,
      starts_at:,
      duration_minutes: 50
    )

    assert result.success?
    assert_equal [], result.errors
    assert_equal patient.id, result.session[:patient_id]
    assert_equal psychologist.id, result.session[:psychologist_id]
    assert_equal starts_at.to_i, result.session[:starts_at].to_i
    assert_equal (starts_at + 50.minutes).to_i, result.session[:ends_at].to_i
  end

  test "fails when patient does not belong to psychologist" do
    result = ScheduleSessionService.call(
      psychologist: psychologists(:one),
      patient: patients(:two),
      starts_at: 1.day.from_now,
      duration_minutes: 50
    )

    assert_not result.success?
    assert_includes result.errors, "paciente não pertence ao psicólogo informado"
  end

  test "fails with past start time" do
    result = ScheduleSessionService.call(
      psychologist: psychologists(:one),
      patient: patients(:one),
      starts_at: 1.hour.ago,
      duration_minutes: 50
    )

    assert_not result.success?
    assert_includes result.errors, "a sessão deve ser agendada no futuro"
  end

  test "fails with non-positive duration" do
    result = ScheduleSessionService.call(
      psychologist: psychologists(:one),
      patient: patients(:one),
      starts_at: 1.day.from_now,
      duration_minutes: 0
    )

    assert_not result.success?
    assert_includes result.errors, "duração deve ser maior que zero"
  end
end
