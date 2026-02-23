module Patients
  class EraseDataService
    Result = Struct.new(:success?, :errors, keyword_init: true)

    def self.call(...)
      new(...).call
    end

    def initialize(patient:)
      @patient = patient
    end

    def call
      return Result.new(success?: false, errors: ["paciente é obrigatório"]) if patient.blank?
      return Result.new(success?: true, errors: []) if patient.data_erased_at.present?

      patient.transaction do
        patient.update!(
          name: "Paciente removido",
          email: nil,
          phone: nil,
          cpf: nil,
          notes: nil,
          consent_given: false,
          consent_revoked_at: Time.current,
          data_erased_at: Time.current
        )
      end

      Result.new(success?: true, errors: [])
    rescue StandardError => e
      Result.new(success?: false, errors: [e.message])
    end

    private

    attr_reader :patient
  end
end
