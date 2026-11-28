# VK for iPhone

A lightweight SwiftUI wrapper that opens https://vk.ru in WKWebView.

- Standalone iPhone app and VK icon
- Full-screen embedded website (no Safari address bar)
- Persistent WKWebView cookies/session
- Back, forward, refresh, swipe navigation, loading progress
- VK links stay in the app; unrelated links open externally

**Notifications:** this wrapper does not implement native VK push notifications. WKWebView alone cannot guarantee native VK push; VK must support notifications in its embedded website or provide an authorized push integration.

The CI workflow creates an **unsigned IPA**. It must be signed with your Apple ID using AltStore/Sideloadly or Xcode before installation. Free provisioning typically expires after 7 days.
