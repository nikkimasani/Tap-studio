# Tap Studio for iPhone (writes NFC tags)

Native SwiftUI app. Build tags, tap "Write to Tag", hold the iPhone to the tag. Uses the same link format as the web app, so tapping the tag runs the action.

Needs: a Mac with Xcode 15+, a paid Apple Developer account (Core NFC is not available on free accounts), an iPhone 7 or later.

1. `brew install xcodegen`
2. Put your Team ID in `project.yml` (DEVELOPMENT_TEAM).
3. `cd ios && xcodegen && open TapStudio.xcodeproj`
4. In Xcode > Signing & Capabilities, confirm "Near Field Communication Tag Reading" is on. Run on your iPhone.

Untested: I could not build this without Xcode. Expect to fix small compile errors on the first run.
