require "test_helper"

class TherapySessionTest < ActiveSupport::TestCase
  test "invalid when ends_at is before starts_at" do
    Current.set(psychologist: psychologists(:one)) do
      session = TherapySession.new(
        patient: patients(:one),
        starts_at: 1.day.from_now,
        ends_at: 1.day.from_now - 10.minutes
      )

      assert_not session.valid?
      assert_includes session.errors[:ends_at], "deve ser posterior ao início"
    end
  end
end
