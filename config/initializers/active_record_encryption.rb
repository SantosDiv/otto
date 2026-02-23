# frozen_string_literal: true

credentials = Rails.application.credentials.active_record_encryption || {}

primary_key = credentials[:primary_key] || ENV["ACTIVE_RECORD_ENCRYPTION_PRIMARY_KEY"]
deterministic_key = credentials[:deterministic_key] || ENV["ACTIVE_RECORD_ENCRYPTION_DETERMINISTIC_KEY"]
key_derivation_salt = credentials[:key_derivation_salt] || ENV["ACTIVE_RECORD_ENCRYPTION_KEY_DERIVATION_SALT"]

if [primary_key, deterministic_key, key_derivation_salt].any?(&:blank?)
  if Rails.env.production?
    raise "Configure active_record_encryption keys via credentials or environment variables"
  end

  generator = ActiveSupport::KeyGenerator.new(Rails.application.secret_key_base, iterations: 1000)

  primary_key ||= Base64.strict_encode64(generator.generate_key("active_record_encryption_primary_key", 32))
  deterministic_key ||= Base64.strict_encode64(generator.generate_key("active_record_encryption_deterministic_key", 32))
  key_derivation_salt ||= Base64.strict_encode64(generator.generate_key("active_record_encryption_key_derivation_salt", 32))
end

Rails.application.config.active_record.encryption.primary_key = primary_key
Rails.application.config.active_record.encryption.deterministic_key = deterministic_key
Rails.application.config.active_record.encryption.key_derivation_salt = key_derivation_salt
Rails.application.config.active_record.encryption.support_unencrypted_data = true
