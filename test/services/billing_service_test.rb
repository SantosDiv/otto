require "test_helper"

class BillingServiceTest < ActiveSupport::TestCase
  test "calculates invoice totals" do
    patient = patients(:one)

    result = BillingService.call(
      patient:,
      psychologist: psychologists(:one),
      sessions_count: 2,
      discount_cents: 1000,
      extra_cents: 500
    )

    assert result.success?
    assert_equal [], result.errors
    assert_equal 30000, result.invoice[:subtotal_cents]
    assert_equal 29500, result.invoice[:total_cents]
  end

  test "fails when patient is from another psychologist" do
    result = BillingService.call(
      patient: patients(:two),
      psychologist: psychologists(:one),
      sessions_count: 1
    )

    assert_not result.success?
    assert_includes result.errors, "paciente não pertence ao psicólogo informado"
  end

  test "fails when session price is missing" do
    patient = patients(:one)
    patient.session_price_cents = nil

    result = BillingService.call(
      patient:,
      sessions_count: 1
    )

    assert_not result.success?
    assert_includes result.errors, "valor por sessão é obrigatório"
  end

  test "fails when discount is greater than gross total" do
    result = BillingService.call(
      patient: patients(:one),
      sessions_count: 1,
      discount_cents: 20_000,
      extra_cents: 0
    )

    assert_not result.success?
    assert_includes result.errors, "desconto não pode ser maior que o total bruto"
  end
end
