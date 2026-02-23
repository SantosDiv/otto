require "rails_helper"

RSpec.describe BillingService do
  it "calculates invoice totals" do
    patient = create(:patient, session_price_cents: 15_000)

    result = described_class.call(
      patient: patient,
      psychologist: patient.psychologist,
      sessions_count: 2,
      discount_cents: 1_000,
      extra_cents: 500
    )

    expect(result.success?).to be(true)
    expect(result.invoice[:subtotal_cents]).to eq(30_000)
    expect(result.invoice[:total_cents]).to eq(29_500)
  end

  it "fails when patient belongs to another psychologist" do
    patient = create(:patient)
    another_psychologist = create(:psychologist)

    result = described_class.call(
      patient: patient,
      psychologist: another_psychologist,
      sessions_count: 1
    )

    expect(result.success?).to be(false)
    expect(result.errors).to include("paciente não pertence ao psicólogo informado")
  end
end
