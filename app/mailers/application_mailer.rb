class ApplicationMailer < ActionMailer::Base
  default from: Rails.application.credentials.dig(:smtp, :from) || "no-reply@otto.local"
  layout "mailer"
end
