class BillingService
  Result = Struct.new(:success?, :invoice, :errors, keyword_init: true)

  def self.call(...)
    new(...).call
  end

  def initialize(patient:, sessions_count:, psychologist: nil, session_price_cents: nil, discount_cents: 0, extra_cents: 0)
    @patient = patient
    @sessions_count = sessions_count
    @psychologist = psychologist
    @session_price_cents = session_price_cents
    @discount_cents = discount_cents
    @extra_cents = extra_cents
  end

  def call
    count = normalize_integer(sessions_count)
    price_cents = normalize_integer(session_price_cents || patient&.session_price_cents)
    discount = normalize_integer(discount_cents)
    extra = normalize_integer(extra_cents)

    errors = validate(count, price_cents, discount, extra)
    return Result.new(success?: false, invoice: nil, errors:) if errors.any?

    subtotal_cents = price_cents * count
    total_cents = subtotal_cents + extra - discount

    invoice = {
      patient_id: patient.id,
      psychologist_id: patient.psychologist_id,
      sessions_count: count,
      session_price_cents: price_cents,
      subtotal_cents: subtotal_cents,
      discount_cents: discount,
      extra_cents: extra,
      total_cents: total_cents
    }

    Result.new(success?: true, invoice:, errors: [])
  end

  private

  attr_reader :patient, :sessions_count, :psychologist, :session_price_cents, :discount_cents, :extra_cents

  def validate(count, price_cents, discount, extra)
    errors = []

    errors << "paciente é obrigatório" if patient.blank?

    if psychologist.present? && patient.present? && patient.psychologist_id != psychologist.id
      errors << "paciente não pertence ao psicólogo informado"
    end

    errors << "quantidade de sessões deve ser maior que zero" if count.nil? || count <= 0
    errors << "valor por sessão é obrigatório" if price_cents.nil?
    errors << "valor por sessão não pode ser negativo" if price_cents.present? && price_cents.negative?
    errors << "desconto não pode ser negativo" if discount.nil? || discount.negative?
    errors << "acréscimo não pode ser negativo" if extra.nil? || extra.negative?

    if count.present? && count.positive? && price_cents.present? && price_cents >= 0 && discount.present? && extra.present?
      subtotal_cents = count * price_cents
      errors << "desconto não pode ser maior que o total bruto" if discount > subtotal_cents + extra
    end

    errors
  end

  def normalize_integer(value)
    Integer(value)
  rescue ArgumentError, TypeError
    nil
  end
end
