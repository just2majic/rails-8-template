Resend.api_key = ENV.fetch("RESEND_API_KEY")

Rails.application.config.action_mailer.delivery_method = :resend
