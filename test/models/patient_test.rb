require "test_helper"

class PatientTest < ActiveSupport::TestCase
  test "returns only records from current tenant" do
    Current.set(psychologist: psychologists(:one)) do
      assert_equal [patients(:one).id], Patient.pluck(:id)
    end
  end

  test "assigns current psychologist on create" do
    Current.set(psychologist: psychologists(:one)) do
      patient = Patient.create!(name: "Novo Paciente", consent_given: true)
      assert_equal psychologists(:one), patient.psychologist
    end
  end

  test "returns none without current tenant" do
    Current.reset
    assert_equal 0, Patient.count
  end

  test "normalizes cpf before validation" do
    Current.set(psychologist: psychologists(:one)) do
      patient = Patient.create!(name: "Paciente CPF", cpf: "123.456.789-01", consent_given: true)
      assert_equal "12345678901", patient.cpf
    end
  end

  test "validates cpf format" do
    Current.set(psychologist: psychologists(:one)) do
      patient = Patient.new(name: "Paciente Inválido", cpf: "123")
      assert_not patient.valid?
      assert_includes patient.errors[:cpf], "deve conter 11 dígitos"
    end
  end

  test "stores sensitive data encrypted at rest" do
    Current.set(psychologist: psychologists(:one)) do
      note = "anotação clínica sigilosa"
      cpf = "12345678901"
      patient = Patient.create!(name: "Paciente Seguro", notes: note, cpf: cpf, consent_given: true)

      raw_notes = Patient.connection.select_value("SELECT notes FROM patients WHERE id = #{patient.id}")
      raw_cpf = Patient.connection.select_value("SELECT cpf FROM patients WHERE id = #{patient.id}")

      refute_equal note, raw_notes
      refute_equal cpf, raw_cpf
    end
  end

  test "requires lgpd consent on create" do
    Current.set(psychologist: psychologists(:one)) do
      patient = Patient.new(name: "Sem Consentimento", consent_given: false)

      assert_not patient.valid?
      assert_includes patient.errors[:consent_given], "deve ser confirmado para tratamento dos dados"
    end
  end

  test "sets consent timestamp when consent is given" do
    Current.set(psychologist: psychologists(:one)) do
      patient = Patient.create!(name: "Com Consentimento", consent_given: true)

      assert patient.consent_given_at.present?
      assert_nil patient.consent_revoked_at
    end
  end
end
