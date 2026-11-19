# TaguchimailPush

TaguchimailPush is an iOS library for handling Taguchi push notifications: it enriches notifications in a notification service extension (sound, image attachments, open tracking), pre-downloads and securely caches In-App Message (IAM) payloads, displays IAMs in the host app, and links subscriber devices to Taguchi.

![Platform](https://img.shields.io/badge/platform-iOS%2015%2B-blue?style=flat-square)
![Xcode](https://img.shields.io/badge/Xcode-26.6%2B-orange?style=flat-square)
![SPM](https://img.shields.io/badge/Swift%20Package%20Manager-compatible-brightgreen?style=flat-square)

## Requirements

- iOS 15.0+
- Xcode 26.6 or later (the binary's module interfaces are built with Swift 6.3)
- A [Notification Service Extension](https://developer.apple.com/documentation/usernotifications/unnotificationserviceextension) target for notification enrichment and IAM pre-fetching
- An [App Group](https://developer.apple.com/documentation/xcode/configuring-app-groups) shared between the app and the extension when using In-App Messages, so the encrypted IAM cache is accessible to both

When you pass an `applicationGroupIdentifier`, the AES encryption key is stored in the Keychain using the App Group identifier as the Keychain access group (`kSecAttrAccessGroup`). On iOS, App Group identifiers (`group.…`) are valid Keychain access groups covered by the App Groups entitlement itself — no separate Keychain Sharing capability or team-ID prefix is needed — but the **same App Group must be enabled on both the app target and the notification service extension target**, otherwise the extension-cached IAM cannot be decrypted by the app.

## Installation

Add the package with Swift Package Manager in Xcode via **File ▸ Add Package Dependencies…** using this repository URL:

```text
https://github.com/taguchimail/taguchimailpushios.git
```

Select the latest tagged release as the dependency rule. Then add the `TaguchimailPush` library product to both your app target and your notification service extension target.

DeviceKit and SimpleToast are statically embedded in the binary, so your app does not add them separately. Their licences are in [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).

## Privacy manifests

The SDK's `PrivacyInfo.xcprivacy` is included in each framework slice of the release archive. It declares collected data and required-reason API use. Inspect the manifest in the downloaded XCFramework when completing your app's privacy disclosures.

The SDK declares its collected data, including user IDs, email addresses, and phone numbers sent when linking a subscriber, with per-type tracking flags and purposes. Its required-reason API declaration covers UserDefaults (`CA92.1`). The SDK leaves `NSPrivacyTracking` and `NSPrivacyTrackingDomains` to the integrating app, where the customer-specific tracking domains are known.

**Integrating apps must declare their actual tracking domains in `NSPrivacyTrackingDomains` in the app's own `PrivacyInfo.xcprivacy`**, with `NSPrivacyTracking` set to `true` when tracking. Review the SDK's declarations alongside the app's own data collection and required-reason API use when completing App Store privacy disclosures. An app-level manifest does not override the SDK's bundled declarations.

List only domains used for tracking, such as a custom click-tracking domain. [iOS blocks requests to listed domains when the user has not granted App Tracking Transparency permission](https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacytrackingdomains). Do not list the `<org>.taguchimail.com` host used for IAMs and subscriber linking merely because the SDK contacts it: blocking that host would stop those functions for users who decline ATT. If the same host also serves tracking, do not omit a real tracking domain to avoid blocking; agree a separate tracking host with your backend owners before release and verify IAMs and linking with ATT denied.

For help setting up an organisation-owned tracking subdomain in Taguchi, see [Setting up tracking domains](https://support.taguchi.com.au/knowledge-base/tracking-and-reporting/click-tracking/how-do-I-setup-custom-click-tracking-in-my-template.html#why-set-up-a-tracking-domain-). That guide covers Taguchi's tracking-domain configuration; check the actual URLs used by your SDK integration when preparing your app's privacy disclosures.

The following sample `PrivacyInfo.xcprivacy` can be a starting point for a client app's **own** privacy practices. It illustrates a tracking-enabled app that collects user IDs, email addresses, and phone numbers. **Specify data usage to match the actual app:** include only the data types it collects, set `NSPrivacyCollectedDataTypeLinked` and `NSPrivacyCollectedDataTypeTracking` for each type, and list only the purposes for which that type is used. The sample's `true` values and five purposes are examples, not defaults for every app.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>NSPrivacyTracking</key>
	<true/>
	<key>NSPrivacyTrackingDomains</key>
	<array>
		<string>tracking.example.com</string>
	</array>
	<key>NSPrivacyCollectedDataTypes</key>
	<array>
		<dict>
			<key>NSPrivacyCollectedDataType</key>
			<string>NSPrivacyCollectedDataTypeUserID</string>
			<key>NSPrivacyCollectedDataTypeLinked</key>
			<true/>
			<key>NSPrivacyCollectedDataTypeTracking</key>
			<true/>
			<key>NSPrivacyCollectedDataTypePurposes</key>
			<array>
				<string>NSPrivacyCollectedDataTypePurposeAppFunctionality</string>
				<string>NSPrivacyCollectedDataTypePurposeDeveloperAdvertising</string>
				<string>NSPrivacyCollectedDataTypePurposeThirdPartyAdvertising</string>
				<string>NSPrivacyCollectedDataTypePurposeAnalytics</string>
				<string>NSPrivacyCollectedDataTypePurposeProductPersonalization</string>
			</array>
		</dict>
		<dict>
			<key>NSPrivacyCollectedDataType</key>
			<string>NSPrivacyCollectedDataTypeEmailAddress</string>
			<key>NSPrivacyCollectedDataTypeLinked</key>
			<true/>
			<key>NSPrivacyCollectedDataTypeTracking</key>
			<true/>
			<key>NSPrivacyCollectedDataTypePurposes</key>
			<array>
				<string>NSPrivacyCollectedDataTypePurposeAppFunctionality</string>
				<string>NSPrivacyCollectedDataTypePurposeDeveloperAdvertising</string>
				<string>NSPrivacyCollectedDataTypePurposeThirdPartyAdvertising</string>
				<string>NSPrivacyCollectedDataTypePurposeAnalytics</string>
				<string>NSPrivacyCollectedDataTypePurposeProductPersonalization</string>
			</array>
		</dict>
		<dict>
			<key>NSPrivacyCollectedDataType</key>
			<string>NSPrivacyCollectedDataTypePhoneNumber</string>
			<key>NSPrivacyCollectedDataTypeLinked</key>
			<true/>
			<key>NSPrivacyCollectedDataTypeTracking</key>
			<true/>
			<key>NSPrivacyCollectedDataTypePurposes</key>
			<array>
				<string>NSPrivacyCollectedDataTypePurposeAppFunctionality</string>
				<string>NSPrivacyCollectedDataTypePurposeDeveloperAdvertising</string>
				<string>NSPrivacyCollectedDataTypePurposeThirdPartyAdvertising</string>
				<string>NSPrivacyCollectedDataTypePurposeAnalytics</string>
				<string>NSPrivacyCollectedDataTypePurposeProductPersonalization</string>
			</array>
		</dict>
	</array>
</dict>
</plist>
```

Replace `tracking.example.com` with each tracking domain the app actually contacts. If the app does not track, set `NSPrivacyTracking` to `false`, remove `NSPrivacyTrackingDomains`, and set `NSPrivacyCollectedDataTypeTracking` to `false` for each data type it still collects. Add the app's own required-reason API declarations where applicable. Review both the app's and SDK's declarations before submitting to the App Store.

## Usage

In your notification service extension, let the library process incoming notifications. IAM payloads referenced by the notification are downloaded and cached (encrypted with AES-256-GCM) before the notification is shown:

```swift
import TaguchimailPush
import UserNotifications

class NotificationService: UNNotificationServiceExtension {
    override func didReceive(
        _ request: UNNotificationRequest,
        withContentHandler contentHandler: @escaping (UNNotificationContent) -> Void
    ) {
        TaguchiPushSDK.handlePushNotificationServiceExtensionDidReceive(
            request,
            applicationGroupIdentifier: "group.com.example.app"
        ) { content in
            contentHandler(content ?? request.content)
        }
    }
}
```

In the host app, overlay the `InAppMessage` view; it automatically checks the queue on appearance, when the app becomes active, and when a notification action requests display:

```swift
import SwiftUI
import TaguchimailPush

struct ContentView: View {
    var body: some View {
        ZStack {
            // Your app content
            InAppMessage(applicationGroupIdentifier: "group.com.example.app")
        }
    }
}
```

`InAppMessage(iamEndpoint:)` can also fetch the latest IAM from the Taguchi IAM API when the queue is empty. For this fallback the view reads the APNs device token from `UserDefaults.standard` under the key `"deviceToken"`, so your app must store the token there (as a string). If no token is stored, the fallback is skipped.

To handle notification taps and action buttons (deep links, browser links, IAM display), forward them from your `UNUserNotificationCenterDelegate`:

```swift
TaguchiPushSDK.performNotificationAction(
    categoryIdentifier: response.notification.request.content.categoryIdentifier,
    actionIdentifier: response.actionIdentifier,
    userInfo: response.notification.request.content.userInfo
)
```

## API

| Symbol | Purpose |
|---|---|
| `TaguchiPushSDK.handlePushNotificationServiceExtensionDidReceive(_:config:applicationGroupIdentifier:completion:)` | Enriches an incoming notification (sound, image attachment, open tracking) and pre-downloads/encrypts any referenced IAM payload. Call from a notification service extension. |
| `TaguchiPushSDK.performNotificationAction(categoryIdentifier:actionIdentifier:userInfo:)` | Executes the action for a tapped notification or action button — opens deep links/URLs (only `https`, the app's own URL schemes and schemes you allow; see [Opening links](#opening-links)), fires click tracking, and triggers queued IAM display. |
| `TaguchiPushSDK.handleDidReceiveRemoteNotification(userInfo:applicationGroupIdentifier:completion:)` | Parses an IAM push payload from `userInfo` and enqueues it; calls the completion handler with a `UIBackgroundFetchResult`. |
| `InAppMessage` | SwiftUI view that displays queued IAMs (fullscreen, partial, top- or bottom-aligned layouts) and handles in-message deep links, clipboard copy, and analytics. |
| `TaguchiPushSDK.enqueueFromUrl(iamUrl:applicationGroupIdentifier:)` / `displayEnqueuedIam(applicationGroupIdentifier:)` | Manually enqueue an IAM from a URL (it must be `https://<instance>.taguchimail.com/iam/<id>`; any other URL is ignored), and trigger display of a queued IAM (no-op when the queue is empty). |
| `TaguchiPushSDK.linkSubscriberToTaguchi(endpoint:deviceToken:application:subscriberTarget:subscriberIdentifier:)` / `unlinkSubscriberToTaguchi(endpoint:deviceToken:subscriberTarget:subscriberIdentifier:)` | Link or unlink a subscriber's APNs device token via the Taguchi subscriber endpoint, `https://<host>/apiv5_unauth/prod/<endpointId>/subscriber`, where `<endpointId>` is the endpoint ID from your Taguchi integration settings. See [Data sent when linking a subscriber](#data-sent-when-linking-a-subscriber). `subscriberTarget` must be `"ref"`, `"email"`, or `"phone"`. |
| `TaguchiPushSDK.addNotificationCategories(notificationCenter:notificationCategories:)` | Registers notification categories and action buttons with `UNUserNotificationCenter`. |
| `TaguchimailPushConfig` | Optional configuration (for example a custom `notificationSound`) passed to `handlePushNotificationServiceExtensionDidReceive`. |

## Data sent when linking a subscriber

`linkSubscriberToTaguchi` sends an HTTPS `POST` with a JSON body to the endpoint you pass. It sends:

- The subscriber identifier you supply: an email address, phone number or reference, according to `subscriberTarget` (`"email"`, `"phone"` or `"ref"`).
- One push binding for the device, with these fields:
  - `application`: the app's bundle ID (or the `application` value you pass).
  - `deviceToken`: the APNs device token.
  - `bindingType`: `apn`.
  - `deviceType`: `ios`.
  - `deviceModel`: the device model name.
  - `deviceLanguageCode`: the device's preferred language.
  - `trackingAllowedTimestamp`: `true` only when the user has authorised App Tracking Transparency, otherwise `false`.

`unlinkSubscriberToTaguchi` sends an HTTPS `POST` with the subscriber identifier and a binding that has only the `deviceToken` and `delete: true`, which removes that device's binding.

The SDK sends nothing to this endpoint unless your app calls one of these functions.

## Opening links

The SDK opens a link from a notification action or an in-app message only when it is `https`, uses one of your app's own URL schemes (`CFBundleURLTypes`), or uses a scheme you allow. Everything else (`http`, `tel:`, `mailto:`, `javascript:`, `file:` and so on) is ignored. To allow more schemes, call:

```swift
TaguchiPushSDK.setAdditionalAllowedURLSchemes(["tel", "mailto"])
```

When you pass a `navigateToDeeplink` callback to `InAppMessage`, links in the message go only to that callback, and the SDK opens nothing itself. Bridge deep links pass their raw string; HTML links pass WebKit's resolved absolute URL. Your app is responsible for validating callback values.

HTML link hand-offs leave the IAM visible with its content unchanged (UAT19), whether the link is opened, delivered to your callback, or dropped. A `navigateToDeeplink` or `dismissIAM` bridge message still dismisses the IAM.

WebKit also reports JavaScript-triggered anchor clicks (`element.click()`) as link activations. These use the same hand-off path; this policy does not guarantee a physical user gesture.

## Breaking changes

The public class has been renamed from `TaguchimailPush` to `TaguchiPushSDK`. Keep `import TaguchimailPush` and update calls to its static methods, for example `TaguchimailPush.performNotificationAction(...)` becomes `TaguchiPushSDK.performNotificationAction(...)`.

The previous public APIs `TaguchimailPush.handleNotificationAction(categoryIdentifier:actionIdentifier:userInfo:)` and `TaguchimailPush.getLinkingUrlFromNotification(...)` have been removed. Migrate to `TaguchiPushSDK.performNotificationAction(categoryIdentifier:actionIdentifier:userInfo:)`, which handles the same `link`, `deeplink`, `url`, and `iam` action values but performs the action (opening the URL or triggering IAM display) directly instead of returning values to the caller.

The logger subsystem is now `com.taguchi.TaguchimailPush` (it was `com.taguchi.TagcuhimailPush`), so update any log filters that use the old name.

## Support

This repository does not accept GitHub issues. Email bug reports and questions to security@taguchi.com.au. For security vulnerabilities, follow [the private reporting instructions](SECURITY.md).

Debug symbols (dSYMs) for the SDK are not distributed.

## License

TaguchimailPush is licensed under the terms in [LICENSE](LICENSE). Third-party components are listed in [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).

Taguchi and TaguchimailPush are trademarks of TaguchiMarketing Pty Ltd; the licence does not grant permission to use them.
