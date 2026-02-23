require "rails_helper"

RSpec.describe ScheduleSessionService do
  it "returns a session payload when valid" do
    psychologist = create(:psychologist)
    patient = create(:patient, psychologist: psychologist)
    starts_at = 2.days.from_now.change(sec: 0)

    result = described_class.call(
      psychologist: psychologist,
      patient: patient,
      starts_at: starts_at,
      duration_minutes: 50
    )

    expect(result.success?).to be(true)
    expect(result.session[:patient_id]).to eq(patient.id)
    expect(result.session[:psychologist_id]).to eq(psychologist.id)
    expect(result.session[:ends_at].to_i).to eq((starts_at + 50.minutes).to_i)
  end

  it "fails for past sessions" do
    psychologist = create(:psychologist)
    patient = create(:patient, psychologist: psychologist)

    result = described_class.call(
      psychologist: psychologist,
      patient: patient,
      starts_at: 1.hour.ago,
      duration_minutes: 50
    )

    expect(result.success?).to be(false)
    expect(result.errors).to include("a sessão deve ser agendada no futuro")
  end
end
