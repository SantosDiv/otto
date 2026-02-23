FactoryBot.define do
  factory :psychologist do
    sequence(:email) { |n| "psychologist#{n}@example.com" }
    password { "password123" }
    password_confirmation { "password123" }

    trait :with_google_calendar do
      google_calendar_connected { true }
      google_calendar_access_token { "access-token" }
      google_calendar_refresh_token { "refresh-token" }
      google_calendar_token_expires_at { 1.hour.from_now }
      google_calendar_id { "primary" }
    end
  end
end
