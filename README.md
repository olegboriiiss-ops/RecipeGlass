# RecipeGlass

A native SwiftUI recipe app for iPhone, with an iOS 26 Liquid Glass-inspired interface.

## Included

- Recipe feed with search and meal categories
- Recipe details, ingredients and step checklist
- Favorites and shopping list
- Local cooking reminders
- Light and dark appearance
- iOS 26 glass materials with a fallback for iOS 18+

## Build locally

Requirements: macOS, Xcode 16 or newer, and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```sh
brew install xcodegen
xcodegen generate
open RecipeGlass.xcodeproj
```

Select the RecipeGlass scheme and an iPhone simulator or connected device in Xcode.

## GitHub Actions

The workflow in `.github/workflows/ios.yml` builds the simulator target and creates an unsigned iOS device archive on pushes to `main` and pull requests.

The uploaded `.xcarchive` is an unsigned build artifact, **not an installable IPA**. To distribute an installable IPA, configure Apple code-signing credentials and a provisioning profile in GitHub Actions Secrets, then add an export step. Never commit signing certificates, provisioning profiles, or passwords to the repository.

## App identity

- Display name: RecipeGlass
- Bundle identifier: `com.olegboriiiss.RecipeGlass`
- Minimum deployment target: iOS 18.0
