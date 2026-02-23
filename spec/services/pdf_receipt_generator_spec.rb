require "rails_helper"

RSpec.describe Pdf::ReceiptGenerator do
  it "generates a PDF binary" do
    patient = create(:patient)

    pdf = described_class.call(
      patient: patient,
      psychologist: patient.psychologist,
      sessions_count: 2,
      total_cents: 30_000
    )

    expect(pdf).to start_with("%PDF")
    expect(pdf.bytesize).to be > 100
  end
end
