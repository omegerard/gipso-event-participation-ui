# name: gipso-event-participation-ui
# about: Adds UI banners to event topics based on login and RSVP status
# version: 0.21
# authors: Ludo Vangilbergen
# required_version: 2.7.0

register_asset "stylesheets/common/gipso-event-banner.scss"

register_locale(:en, load_file: File.expand_path("../config/locales/client.en.yml", __FILE__))
register_locale(:nl, load_file: File.expand_path("../config/locales/client.nl.yml", __FILE__))

# Define the translation keys that can be overridden
module ::GipsoEvent
  def self.translatable_keys
    %w[
      js.gipso_event.message.going
      js.gipso_event.message.not_going
      js.gipso_event.message.not_registered
      js.gipso_event.message.login_required
    ]
  end
end

after_initialize do
  # Load the translation override system
  require_relative 'lib/translation_override_patch'
  
  # Apply translation overrides
  ::GipsoEvent::TranslationOverridePatch.apply_overrides
  
  # Your existing initialization code
  require_dependency 'discourse_post_event/invitees_controller'
  require_relative 'lib/invitees_controller_patch'
  ::DiscoursePostEvent::InviteesController.prepend(::Gipso::InviteesControllerPatch)

  require_dependency 'post_serializer'
  require_relative 'lib/post_serializer_patch'
  ::PostSerializer.prepend(::Gipso::PostSerializerPatch)

  Rails.logger.info("🌍 en.yml keys: #{I18n.t('js.gipso_event.message').inspect}")

  require_dependency 'discourse_post_event/invitee'
  require_relative 'lib/gipso_invitee_extension'
  ::DiscoursePostEvent::Invitee.include(::Gipso::InviteeExtension)
end
