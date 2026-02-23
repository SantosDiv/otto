require "rails_helper"

RSpec.describe Patient, type: :model do
  describe "tenant scope" do
    it "returns only records from current psychologist" do
      psychologist_one = create(:psychologist)
      psychologist_two = create(:psychologist)
      patient_one = nil

      Current.set(psychologist: psychologist_one) do
        patient_one = create(:patient, psychologist: psychologist_one)
      end

      Current.set(psychologist: psychologist_two) do
        create(:patient, psychologist: psychologist_two)
      end

      Current.set(psychologist: psychologist_one) do
        expect(Patient.pluck(:id)).to eq([patient_one.id])
      end
    end
  end

  describe "validations" do
    it "normalizes cpf before validation" do
      Current.set(psychologist: create(:psychologist)) do
        patient = build(:patient, cpf: "123.456.789-01")
        patient.save!

        expect(patient.cpf).to eq("12345678901")
      end
    end

    it "requires lgpd consent on create" do
      Current.set(psychologist: create(:psychologist)) do
        patient = build(:patient, consent_given: false)

        expect(patient).not_to be_valid
        expect(patient.errors[:consent_given]).to include("deve ser confirmado para tratamento dos dados")
      end
    end
  end
end
