require "rails_helper"

RSpec.describe TherapySession, type: :model do
  it "is invalid when ends_at is before starts_at" do
    psychologist = create(:psychologist)

    Current.set(psychologist: psychologist) do
      session = build(
        :therapy_session,
        psychologist: psychologist,
        patient: create(:patient, psychologist: psychologist),
        starts_at: 1.day.from_now,
        ends_at: 1.day.from_now - 10.minutes
      )

      expect(session).not_to be_valid
      expect(session.errors[:ends_at]).to include("deve ser posterior ao início")
    end
  end
end
