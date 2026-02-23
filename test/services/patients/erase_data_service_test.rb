require "test_helper"

class PatientsEraseDataServiceTest < ActiveSupport::TestCase
  test "anonymizes patient personal data" do
    patient = patients(:one)

    result = Patients::EraseDataService.call(patient: patient)

    assert result.success?
    patient.reload
    assert_equal "Paciente removido", patient.name
    assert_nil patient.email
    assert_nil patient.phone
    assert_nil patient.cpf
    assert_nil patient.notes
    assert_not patient.consent_given?
    assert patient.consent_revoked_at.present?
    assert patient.data_erased_at.present?
  end

  test "returns success when patient is already anonymized" do
    patient = patients(:one)
    patient.update!(data_erased_at: Time.current)

    result = Patients::EraseDataService.call(patient: patient)

    assert result.success?
    assert_equal [], result.errors
  end

  test "fails without patient" do
    result = Patients::EraseDataService.call(patient: nil)

    assert_not result.success?
    assert_includes result.errors, "paciente é obrigatório"
  end
end
