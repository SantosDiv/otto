class Patient < ApplicationRecord
  include TenantScoped

  has_many :therapy_sessions, dependent: :destroy

  encrypts :notes
  encrypts :cpf, deterministic: true, downcase: true

  before_validation :normalize_cpf
  before_save :sync_consent_timestamps, if: :will_save_change_to_consent_given?

  validates :name, presence: true
  validates :cpf, format: { with: /\A\d{11}\z/, message: "deve conter 11 dígitos" }, allow_blank: true
  validates :consent_given, acceptance: { accept: true, message: "deve ser confirmado para tratamento dos dados" }, on: :create

  private

  def normalize_cpf
    return if cpf.blank?

    self.cpf = cpf.gsub(/\D/, "")
  end

  def sync_consent_timestamps
    if consent_given?
      self.consent_given_at ||= Time.current
      self.consent_revoked_at = nil
    else
      self.consent_revoked_at ||= Time.current
    end
  end
end
