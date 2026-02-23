require "test_helper"

class PdfReceiptGeneratorTest < ActiveSupport::TestCase
  test "generates a pdf binary" do
    pdf = Pdf::ReceiptGenerator.call(
      patient: patients(:one),
      psychologist: psychologists(:one),
      sessions_count: 2,
      total_cents: 30_000
    )

    assert pdf.start_with?("%PDF")
    assert pdf.bytesize > 100
  end
end
