FactoryBot.define do
  factory :patient do
    association :psychologist
    sequence(:name) { |n| "Paciente #{n}" }
    sequence(:email) { |n| "paciente#{n}@example.com" }
    phone { "11999990000" }
    cpf { "12345678901" }
    notes { "Notas clínicas" }
    session_price_cents { 15_000 }
    consent_given { true }
  end
end
