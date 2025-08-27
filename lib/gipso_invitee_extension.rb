# lib/gipso_invitee_extension.rb
module Gipso
    module InviteeExtension
      def self.included(base)
        base.class_eval do
          after_destroy :gipso_cleanup_group
        end
      end
  
      def gipso_cleanup_group
        event = self.event
        post = event&.post
        return unless post
  
        event = ::DiscoursePostEvent::Event.find_by(id: post.id)
        return unless event
  
        group_name = event.custom_fields["participants_group_name"]
        return if group_name.blank?
  
        group = Group.find_by(name: group_name)
        return unless group && group.users.include?(self.user)
  
        Rails.logger.info("📣 GiPSO HOOK 06290949: Removing user #{self.user.username} from group #{group_name} (invitee destroyed)")
        group.remove(self.user)
  
        category = Category.find_by(name: group_name)
        if category
          key = "gipso_original_notification_level__#{category.id}"
          original_level = self.user.custom_fields[key]
  
          if original_level
            CategoryUser.set_notification_level_for_user(self.user, original_level.to_i, category.id)
            self.user.custom_fields.delete(key)
            self.user.save_custom_fields
            Rails.logger.info("📣 GiPSO HOOK 06290949: Restored notification level #{original_level} for #{self.user.username} on category #{category.name}")
          end
        end
      rescue => e
        Rails.logger.warn("📣 GiPSO HOOK ERROR 06290949: #{e.class} - #{e.message}")
      end
    end
end
  