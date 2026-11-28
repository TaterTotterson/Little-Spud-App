# Tater Assistant App Store Metadata Draft

## App Information

- Name: Tater Assistant
- Subtitle: Pocket companion for Tater
- Bundle ID: `com.tatertotterson.littlespud.ios`
- SKU: `little-spud-ios`
- Primary category: Productivity
- Secondary category: Utilities
- Platforms: iPhone and iPad
- Price: Free

## Description

Tater Assistant is the native mobile companion for your self-hosted Tater.

Pair the app with your Tater instance, then chat from your iPhone or iPad, receive device notifications, use voice input, hear TTS replies, join Sat Chats, and view connected cameras.

The app does not require a hosted account. It connects directly to the Tater URLs you configure, including a local address and your own away-from-home route. Apple Push Notification service delivers wake-up alerts; the app fetches the notification content from your paired Tater.

Features:

- Pair with Tater by scanning a SpudLink QR code.
- Chat with your Tater assistant from iPhone or iPad.
- Show tool-progress messages while Tater works.
- Display images, audio, and video responses in chat.
- Receive private Tater notifications and reconcile removed Awareness events automatically.
- Use voice input and TTS with your paired Tater.
- Start audio or video Sat Chats with compatible Tater satellites.
- View live camera and doorbell streams exposed by your Tater integrations.
- Switch between Home/LAN and Away/Tater Tunnel routes.
- Preview the app with built-in local demo mode before pairing.

The app works best with a current Tater install that has SpudLink enabled. Project information and setup guidance are available at https://taterassistant.com.

## Promotional Text

Chat with your private Tater, join Sat Chats, view cameras, receive alerts, and control your connected home.

## Keywords

Tater,Little Spud,local AI,self hosted,assistant,voice,automation,smart home,chat,private AI

## What's New

Little Spud is now Tater Assistant, with a new robot icon and a redesigned interface. Your existing pairing carries over.

• Start on Home for your daily brief, live updates, and direct room controls.
• Browse music with a refreshed player and library, and see camera previews as they load.
• Open notification photos and clips full screen, with pinch-to-zoom and panning.
• Scan a QR code to pair and optionally link to a person in Tater.
• Follow Tater’s shared theme. With Manage Settings access, you can manage models, voice samples, and satellites from the app.

## Support URL

https://taterassistant.com

## Privacy Policy URL

https://taterassistant.com

TODO: Replace with a dedicated privacy policy URL if we publish one before submission.

## App Review Notes

Use the contents of `APP_REVIEW_NOTES.md`.

## Privacy Answers Draft

Tater Assistant does not use third-party analytics or advertising tracking.

Data stays on the user's device or is sent directly to the user's configured Tater instance:

- User content: chat messages, voice transcripts, media prompts, and attachments are sent to the user's paired Tater instance when the user chooses to send them.
- Audio data: microphone audio is sent to the user's paired Tater instance only while voice input is active.
- Photos/media: selected media may be sent to the user's paired Tater instance only when the user chooses to attach or request media handling.
- Identifiers: the app stores a local pairing token for the user's Tater instance in the iOS Keychain.
- Diagnostics: the app does not collect cloud diagnostics or analytics.

## ATS / Network Note

The app intentionally allows local and user-configured network connections because Tater is self-hosted. Users may pair with local HTTP LAN addresses, private VPN routes, private tunnel routes, or Tater Tunnel addresses. Away-from-home public routes should use HTTPS where the user's setup supports it.

## Screenshot Checklist

- iPhone pairing screen with the Tater app name.
- iPhone demo chat showing tool-progress message and final reply.
- iPhone media response in chat.
- iPhone voice/TTS controls visible.
- iPad pairing screen.
- iPad chat screen.
