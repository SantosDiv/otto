require "test_helper"

class PatientsControllerTest < ActionDispatch::IntegrationTest
  test "redirects index when unauthenticated" do
    get patients_path
    assert_redirected_to new_psychologist_session_path
  end

  test "shows only tenant records in index" do
    sign_in psychologists(:one)
    patient_one = Patient.unscoped.find_by!(name: "Paciente One")
    patient_two = Patient.unscoped.find_by!(name: "Paciente Two")

    get patients_path

    assert_response :success
    assert_includes @response.body, patient_one.name
    refute_includes @response.body, patient_two.name
    assert_includes @response.body, "Abrir chat Otto"
  end

  test "cannot access patient from another tenant" do
    sign_in psychologists(:one)
    patient_two = Patient.unscoped.find_by!(name: "Paciente Two")
    assert_not_equal psychologists(:one).id, patient_two.psychologist_id

    get patient_path(patient_two)

    assert_response :not_found
  end

  test "anonymizes personal data by lgpd request" do
    sign_in psychologists(:one)
    patient_one = Patient.unscoped.find_by!(name: "Paciente One")

    patch erase_personal_data_patient_path(patient_one)

    assert_redirected_to patient_path(patient_one)
    follow_redirect!
    assert_includes @response.body, "Dados pessoais removidos conforme solicitação LGPD"

    patient_one.reload
    assert_equal "Paciente removido", patient_one.name
    assert_nil patient_one.email
    assert_nil patient_one.phone
    assert_nil patient_one.notes
    assert patient_one.data_erased_at.present?
  end

  test "cannot anonymize patient from another tenant" do
    sign_in psychologists(:one)
    patient_two = Patient.unscoped.find_by!(name: "Paciente Two")

    patch erase_personal_data_patient_path(patient_two)

    assert_response :not_found
  end
end
