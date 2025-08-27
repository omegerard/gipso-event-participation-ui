# Gipso Event Participation UI

A Discourse plugin that extends calendar events with automated user participation management, access control, and seamless event registration workflow.

## ✨ Features

### 🔐 Smart Authentication Handling
- **Guest User Experience**: Non-logged-in users see a prompt to log in before they can register for events
- **Seamless Integration**: Maintains Discourse's native authentication flow

### 🎯 Event Participation Management
- **GOING/NOT GOING**: Intuitive button interface for event registration
- **Real-time Status**: Immediate visual feedback on registration status
- **User Guidance**: Clear instructions throughout the registration process

### 🔒 Automated Access Control
- **Dynamic Group Management**: Automatically adds users to appropriate access groups when they register
- **Private Categories**: Creates exclusive category spaces for each event
- **Secure Access**: Ensures only registered participants can access event materials

### 📋 User Communication
- **Smart Notifications**: Informs users about registration requirements and benefits
- **Direct Links**: Provides convenient access to event categories after registration
- **Status Awareness**: Keeps users informed about their current registration status

## 🚀 Installation

### For Discourse Administrators
1. Add the plugin to your Discourse's `plugins` directory:
   ```bash
   cd /var/discourse/plugins
   git clone https://github.com/omegerard/gipso-event-participation-ui.git
