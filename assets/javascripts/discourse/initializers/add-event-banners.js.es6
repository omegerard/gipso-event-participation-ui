import { withPluginApi } from "discourse/lib/plugin-api";

export default {
  name: "gipso-event-banners",

  initialize() {
    console.log("[GIPSO PLUGIN] Initializer running");
    withPluginApi("0.8.7", (api) => {
      console.log("[GIPSO PLUGIN] Plugin API available");


      // define helper functions here...
      
      const handleRSVPChange = ({ postId, status, infoTopicUrl }) => {
        const banner = document.getElementById("gipso-message");
      
        if (!banner) {
          console.warn("[GIPSO PLUGIN] ❌ #gipso-message element not found");
          return;
        }
        console.log("status: ", status);
        banner.innerHTML = getGipsoBannerMessage(status, infoTopicUrl);
      };


      // register event listeners inside plugin API block
      api.onAppEvent("calendar:create-invitee-status", handleRSVPChange);
      api.onAppEvent("calendar:update-invitee-status", handleRSVPChange);
      api.onAppEvent("calendar:invitee-left-event", handleRSVPChange);

      const getGipsoBannerMessage = (status, infoTopicUrl = null) => {
        switch (status) {
          case "going":
            return I18n.t("gipso_event.message.going", { url: infoTopicUrl || "#" });
          case "not_going":
            return I18n.t("gipso_event.message.not_going");
          case "not_registered":
          case "unknown":  // optionally handle this explicitly if your plugin emits it
            return I18n.t("gipso_event.message.not_registered");
          case "login_required":
            return I18n.t("gipso_event.message.login_required");
          default:
            console.warn(`[GIPSO PLUGIN] ⚠️ Unexpected status: ${status}`);
            return I18n.t("gipso_event.message.not_registered");
        }
      };


      api.includePostAttributes(
        "show_event_logged_in_banner",
        "show_event_logged_out_banner",
        "event_participation_data",
        "gipso_debug"
      );



      function insertBannerIfNeeded(postModel, cookedElement) {
        const eventElement = cookedElement.querySelector(".discourse-post-event");
        if (!eventElement) return;
      
        let banner = document.querySelector("#gipso-message");
      
        const showLoginBanner = postModel.show_event_logged_out_banner;
        const showParticipantBanner = postModel.show_event_logged_in_banner;
        const eventData = postModel.event_participation_data;
      
        console.log("[GIPSO PLUGIN] ✅ Banner check triggered");
        console.log("  🔹 showLoginBanner:", showLoginBanner);
        console.log("  🔹 showParticipantBanner:", showParticipantBanner);
        console.log("  🔹 eventData:", eventData);
      
        let html = "";

        if (showLoginBanner) {
          html = `<div class="event-info-banner warning" id="gipso-message">
            ${getGipsoBannerMessage("login_required")}
          </div>`;
        } else if (eventData?.is_participant && eventData.info_topic_url) {
          html = `<div class="event-info-banner success" id="gipso-message">
            ${getGipsoBannerMessage("going", eventData.info_topic_url)}
          </div>`;
        } else if (showParticipantBanner) {
          html = `<div class="event-info-banner info" id="gipso-message">
            ${getGipsoBannerMessage("not_registered")}
          </div>`;
        }
      
        if (!banner && html) {
          // Banner doesn't exist yet — insert it
          banner = document.createElement("div");
          banner.innerHTML = html;
          eventElement.insertAdjacentElement("afterend", banner);
          console.log("[GIPSO PLUGIN] ✅ Banner inserted.");
        } else if (banner && html) {
          // Banner already exists — update its contents
          banner.outerHTML = html;
          console.log("[GIPSO PLUGIN] ✅ Banner updated.");
        } else if (banner && !html) {
          // Banner exists but shouldn't — remove it
          banner.remove();
          console.log("[GIPSO PLUGIN] ❌ Banner removed (no longer needed).");
        } else {
          console.log("[GIPSO PLUGIN] ⚠️ No banner shown – no condition matched");
        }
      }
      

      api.decorateCookedElement((cooked, helper) => {
        console.log("[GIPSO PLUGIN] decorateCookedElement triggered");

        const eventElement = cooked.querySelector(".discourse-post-event");
        if (!eventElement) {
          console.log("[GIPSO PLUGIN] ❌ No .discourse-post-event found – skipping");
          return;
        }

        const post = helper.getModel?.();
        if (!post) {
          console.log("[GIPSO PLUGIN] ❌ No post model found");
          return;
        }

        insertBannerIfNeeded(post, cooked);

        const observer = new MutationObserver(() => {
          console.log("[GIPSO PLUGIN] 🔄 DOM changed – rechecking RSVP state");

          fetch(`/posts.json?topic_id=${post.topic_id}&post_number=${post.post_number}`, {
            headers: { "Cache-Control": "no-cache" },
          })
            .then((res) => res.json())
            .then((json) => {
              const updatedPost = json.post_stream?.posts?.[0];
              if (updatedPost) {
                insertBannerIfNeeded(updatedPost, cooked);
                console.log("[GIPSO PLUGIN] ✅ Updated banner after fetch");
              }
            });
        });

        observer.observe(eventElement, {
          childList: true,
          subtree: true,
        });

        console.log("[GIPSO PLUGIN] 👀 RSVP DOM observer attached");
      });

      const waitForCookedElement = (postId, attempts = 10) => {
        const article = document.querySelector(`.topic-post[data-post-id="${postId}"]`);
        if (!article) {
          if (attempts > 0) {
            requestAnimationFrame(() => waitForCookedElement(postId, attempts - 1));
          } else {
            console.log('[GIPSO PLUGIN] ❌ Still could not find article for postId="${postId}" after waiting');
          }
          return;
        }
      
        const cooked = article.querySelector(".cooked");
        if (!cooked) {
          if (attempts > 0) {
            requestAnimationFrame(() => waitForCookedElement(postId, attempts - 1));
          } else {
            console.log('[GIPSO PLUGIN] ❌ Found article, but no .cooked element inside for postId: ${postId}');
          }
          return;
        }
    
        const postModel = api.store.peekRecord("post", postId);
        if (!postModel) {
          console.log('[GIPSO PLUGIN] ❌ Could not find post model for postId: ${postId}');
          return;
        }
      
        console.log("[GIPSO PLUGIN] ✅ Cooked post found after RSVP – inserting banner");
        insertBannerIfNeeded(postModel, cooked);
      };
      

    });
  },
};