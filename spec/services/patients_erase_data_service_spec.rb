require "rails_helper"

RSpec.describe Patients::EraseDataService do
  it "anonymizes personal patient data" do
    patient = create(:patient, name: "Pessoa", email: "pessoa@example.com")

    result = described_class.call(patient: patient)

    expect(result.success?).to be(true)
    patient.reload
    expect(patient.name).to eq("Paciente removido")
    expect(patient.email).to be_nil
    expect(patient.cpf).to be_nil
    expect(patient.data_erased_at).to be_present
  end
end
