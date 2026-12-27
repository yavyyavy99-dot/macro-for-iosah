# System.Run V5 — iOS custom keyboard starter

This is an Xcode source starter, not an installed IPA. You need a Mac with Xcode to build and sign it.

## What it does
- A SwiftUI app lets you save and edit text notes.
- A custom keyboard extension displays saved notes.
- Tap **Start loop** to repeatedly insert the selected note into the current text field, character by character.
- Tap **Stop** to stop the loop immediately.
- The loop waits 7 seconds after each completed note before typing it again.
- It does **not** press Return, send messages, or submit anything. Review the text and send it yourself.
- Optional trigger replacements work only when you type through this keyboard:
  - `macro` → `nu e macro pizdo`
  - `auto` → `ce auto imbicilule`
  - `script` → `ce script boule`
  - `afk check` → `is aici orf`

## Xcode setup
1. On a Mac, create a new **iOS App** project named `SystemRun` using SwiftUI.
2. Add a **Custom Keyboard Extension** target named `SystemRunKeyboard`.
3. Add `SharedStore.swift` to both the app and keyboard-extension targets.
4. Add `SystemRunApp.swift` and `ContentView.swift` to the app target.
5. Add `KeyboardViewController.swift` and `KeyboardRootView.swift` to the keyboard-extension target.
6. In **Signing & Capabilities**, add **App Groups** to both targets and select the same group.
7. In `SharedStore.swift`, replace `group.com.example.SystemRun` with your actual App Group identifier.
8. In the keyboard extension's `Info.plist`, confirm:
   - `NSExtensionPointIdentifier` = `com.apple.keyboard-service`
   - `NSExtensionPrincipalClass` = `$(PRODUCT_MODULE_NAME).KeyboardViewController`
   - `RequestsOpenAccess` = `YES` (needed for shared App Group access)
9. Build and run the app on your iPhone. Then enable the keyboard at **Settings → General → Keyboard → Keyboards → Add New Keyboard**.
10. In an app text field, switch to **System.Run** using the globe key.

## Notes
- iOS custom keyboards cannot open arbitrary screens or control Discord in the background.
- The keyboard can only type into the currently focused text field while it is selected.
- The repeat loop is intentionally limited to typing into the draft field. It never sends or submits messages.
