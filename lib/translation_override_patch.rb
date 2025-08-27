module ::GipsoEvent
  module TranslationOverridePatch
    def self.apply_overrides
      # Apply translation overrides for each locale
      LocaleSiteSetting.supported_locales.each do |locale|
        ::GipsoEvent.translatable_keys.each do |key|
          if override = TranslationOverride.where(locale: locale, translation_key: key).first
            I18n.backend.store_translations(locale, { key => override.value }, escape: false)
          end
        end
      end
    end
  end
end

# Reload translations when overrides change
DiscourseEvent.on(:translation_override_changed) do
  ::GipsoEvent::TranslationOverridePatch.apply_overrides
  I18n.reload!
end

DiscourseEvent.on(:translation_override_destroyed) do
  ::GipsoEvent::TranslationOverridePatch.apply_overrides
  I18n.reload!
end
