# lib/invitees_controller_patch.rb
module Gipso
  module InviteesControllerPatch
    def self.prepended(base)
      base.after_action :gipso_handle_invitee_created, only: [:create, :update, :destroy]
    end

    private

    def gipso_handle_invitee_created
      Rails.logger.warn("📣 GiPSO PATCH 06290949: InviteesController#create called!")
      Rails.logger.warn("📣 GiPSO PATCH 06290949: Response content_type = #{response.content_type.inspect}")
      return unless response.content_type&.include?("application/json")
      Rails.logger.warn("📣 GiPSO PATCH 06290949: Response is JSON")
      return if response.body.blank?

      parsed = JSON.parse(response.body) rescue nil
      Rails.logger.warn("📣 GiPSO PATCH 06290949: Parsed response: #{parsed.inspect}")
      return unless parsed && parsed["invitee"] && parsed["invitee"]["post_id"]

      post_id = parsed["invitee"]["post_id"]
      post = Post.find_by(id: post_id)
      return unless post

      Rails.logger.warn("GiPSO PATCH 06290949: Post ID: #{post.id}, class: #{post.class}")
      event = post.event
      return unless event

      group_name = event.custom_fields["participants_group_name"]
      return if group_name.blank?

      group = Group.find_by(name: group_name)
      return unless group

      invitee_status = parsed["invitee"]["status"]
      Rails.logger.info("GiPSO PATCH 06290949: Invitee status: #{invitee_status.inspect}")

      category = Category.find_by(name: group_name)

      if invitee_status == "going"
        unless group.users.include?(current_user)
          Rails.logger.info("GiPSO PATCH 06290949: Adding user #{current_user.username} to group #{group_name}")
          group.add(current_user)

          if category
            original_level = CategoryUser.lookup_notification_level(current_user.id, category.id)
            current_user.custom_fields["gipso_original_notification_level__#{category.id}"] = original_level
            current_user.save_custom_fields
            CategoryUser.set_notification_level_for_user(current_user, CategoryUser.notification_levels[:watching], category.id)
            Rails.logger.info("📣 GiPSO PATCH 06290949: Set watching level for #{current_user.username} on category #{category.name}")
          end
        end
      else
        if group.users.include?(current_user)
          Rails.logger.info("GiPSO PATCH 06290949: Removing user #{current_user.username} from group #{group_name}")
          group.remove(current_user)

          if category
            key = "gipso_original_notification_level__#{category.id}"
            original_level = current_user.custom_fields[key]

            if original_level
              CategoryUser.set_notification_level_for_user(current_user, original_level.to_i, category.id)
              current_user.custom_fields.delete(key)
              current_user.save_custom_fields
              Rails.logger.info("📣 GiPSO PATCH 06290949: Restored notification level #{original_level} for #{current_user.username} on category #{category.name}")
            end
          end
        end
      end
    rescue => e
      Rails.logger.warn("GiPSO PATCH 06290949: Error in after_action: #{e.class} - #{e.message}")
    end

    def invitee_params(event = nil)
      params.require(:invitee).permit(:status)
    end
  end
end
