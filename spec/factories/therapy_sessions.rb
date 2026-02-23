FactoryBot.define do
  factory :therapy_session do
    association :psychologist
    patient { association :patient, psychologist: psychologist }
    starts_at { 1.day.from_now.change(sec: 0) }
    ends_at { starts_at + 50.minutes }
    notes { "Sessão de acompanhamento" }
  end
end
