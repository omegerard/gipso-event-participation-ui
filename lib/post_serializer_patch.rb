# frozen_string_literal: true

module Gipso
    module PostSerializerPatch
      def self.prepended(base)
        base.class_eval do
          attributes :show_event_logged_in_banner,
                     :show_event_logged_out_banner,
                     :event_participation_data
        end
      end
  
      def show_event_logged_in_banner
        Rails.logger.warn("[GIPSO EVENT PARTICIPATION 0627Eis] Serializer: show_event_logged_in_banner called")
        post = object
        topic = post.topic
        event = DiscoursePostEvent::Event.find_by(id: post.id)
  
        return false unless event
        return false if event.ends_at && event.ends_at < Time.zone.now
        return false unless scope.user.present?
  
        Rails.logger.info("[GIPSO] ✅ User is logged in for event #{event.id}")
        true
      end
  
      def show_event_logged_out_banner
        Rails.logger.warn("[GIPSO EVENT PARTICIPATION 0627Eis] Serializer: show_event_logged_out_banner called")
        post = object
        return false unless post.topic && post.post_number == 1 && post.raw.include?("[event")
  
        event = post.event
        return false unless event
        return false if event.ends_at && event.ends_at < Time.zone.now
        return false if scope.user.present?
  
        Rails.logger.info("[GIPSO] ⚠️ Logged-out user detected for event #{event.id}")
        true
      end
  
      def event_participation_data
        Rails.logger.warn("[GIPSO EVENT PARTICIPATION 0627Eis] Serializer: event_participation_data called")
  
        post = object
        return nil unless post.topic && post.post_number == 1 && post.raw.include?("[event")
  
        event = post.event
        return nil unless event
        user = scope.user
        return nil unless user
  
        participant = event.invitees.find_by(user_id: user.id)
        return nil unless participant
  
        group_name = event.custom_fields["participants_group_name"]
        return nil unless group_name
  
        category = Category.find_by(name: group_name)
        info_topic = category && Topic.where(category_id: category.id).order(:created_at).first
  
        return nil unless info_topic
  
        {
          is_participant: true,
          info_topic_url: info_topic.relative_url
        }
      end
    end
end
  