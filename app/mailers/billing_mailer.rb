class BillingMailer < ApplicationMailer
  def session_receipt(patient:, sessions_count:, total_cents:)
    @patient = patient
    @sessions_count = sessions_count
    @total_cents = total_cents
    psychologist = Psychologist.find(patient.psychologist_id)

    pdf = Pdf::ReceiptGenerator.call(
      patient:,
      psychologist:,
      sessions_count:,
      total_cents:
    )

    attachments["recibo-#{patient.id}-#{Time.current.to_i}.pdf"] = {
      mime_type: "application/pdf",
      content: pdf
    }

    mail(to: patient.email, subject: "Recibo de atendimento") do |format|
      format.text do
        render plain: <<~TEXT
          Olá, #{@patient.name}!

          Segue em anexo o recibo referente a #{@sessions_count} sessão(ões).
          Valor total: #{ActionController::Base.helpers.number_to_currency(@total_cents.to_f / 100.0)}

          Atenciosamente,
          Otto
        TEXT
      end
    end
  end
end
