# Zammad sends every setting with frontend: true to all clients, including
# visitors who are not signed in. Only the signup captcha flag is read through
# App.Config; the admin UI loads everything else through the Setting API. Keep
# the remaining settings (spam engine password, scoring rules, ...) on the server.
class IntakeShieldSettingsBackendOnly < ActiveRecord::Migration[7.0]
  PUBLIC_NAMES = %w[intake_shield_signup_captcha].freeze

  def self.up
    Setting.where('name LIKE ?', 'intake_shield_%').where(frontend: true).where.not(name: PUBLIC_NAMES).find_each do |setting|
      setting.update!(frontend: false)
    end

    begin
      # Also covers the former 20260807000059_sync_captcha_solver_translations,
      # which never ran because it shared its version with another migration.
      load File.expand_path('support/de_translations.rb', __dir__)
      IntakeShieldDeTranslations.apply!
    rescue StandardError => e
      Rails.logger.error "IntakeShield translations sync skipped: #{e.class}: #{e.message}"
    end

    Rails.cache.clear
  end

  def self.down
    # noop — do not expose the settings again
  end
end
