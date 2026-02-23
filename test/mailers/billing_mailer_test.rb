require "test_helper"

class BillingMailerTest < ActionMailer::TestCase
  test "builds session receipt with pdf attachment" do
    patient = patients(:one)

    email = BillingMailer.session_receipt(
      patient:,
      sessions_count: 2,
      total_cents: 30_000
    )

    assert_emails 1 do
      email.deliver_now
    end

    assert_equal [patient.email], email.to
    assert_equal "Recibo de atendimento", email.subject
    assert_equal "application/pdf", email.attachments.first.mime_type
  end
end
