class TherapySession < ApplicationRecord
  include TenantScoped

  belongs_to :patient, strict_loading: true

  validates :starts_at, :ends_at, presence: true
  validate :ends_after_start

  scope :active, -> { where(cancelled_at: nil) }

  private

  def ends_after_start
    return if starts_at.blank? || ends_at.blank?
    return if ends_at > starts_at

    errors.add(:ends_at, "deve ser posterior ao início")
  end
end
