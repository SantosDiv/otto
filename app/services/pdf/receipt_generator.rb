module Pdf
  class ReceiptGenerator
    def self.call(...)
      new(...).call
    end

    def initialize(patient:, psychologist:, sessions_count:, total_cents:, issued_at: Time.current)
      @patient = patient
      @psychologist = psychologist
      @sessions_count = sessions_count
      @total_cents = total_cents
      @issued_at = issued_at
    end

    def call
      Prawn::Document.new(page_size: "A4") do |pdf|
        pdf.text "Otto - Recibo de Atendimento", size: 18, style: :bold
        pdf.move_down 20

        pdf.text "Psicólogo: #{psychologist.email}"
        pdf.text "Paciente: #{patient.name}"
        pdf.text "Data de emissão: #{I18n.l(issued_at, format: :long)}"
        pdf.move_down 10

        pdf.text "Quantidade de sessões: #{sessions_count}"
        pdf.text "Valor total: #{format_currency(total_cents)}", style: :bold
      end.render
    end

    private

    attr_reader :patient, :psychologist, :sessions_count, :total_cents, :issued_at

    def format_currency(cents)
      ActionController::Base.helpers.number_to_currency(cents.to_f / 100.0)
    end
  end
end
