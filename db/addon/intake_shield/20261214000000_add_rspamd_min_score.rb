# Optional score threshold for gateway Rspamd headers without an X-Spam flag
# (X-Spamd-Result score, X-Spamd-Bar fallback).
class AddRspamdMinScore < ActiveRecord::Migration[7.0]
  def self.up
    load File.expand_path('20260807000000_create_base.rb', __dir__)
    CreateBase.create_rspamd_min_score_setting

    begin
      load File.expand_path('support/de_translations.rb', __dir__)
      IntakeShieldDeTranslations.apply!
    rescue StandardError => e
      Rails.logger.error "IntakeShield translations sync skipped: #{e.class}: #{e.message}"
    end

    Rails.cache.clear
  end

  def self.down
    Setting.find_by(name: 'intake_shield_spam_engine_rspamd_min_score')&.destroy
  end
end
