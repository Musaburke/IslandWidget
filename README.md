# Katana Island

A small iOS app that puts a personalised Live Activity in the iPhone's Dynamic Island: a torii gate on one side and a katana on the other, with a sword glint and falling petals you can switch on and off.

Not on the App Store; it runs from Xcode.

<img src="docs/app.jpg" width="320" alt="The app on an iPhone 17 Pro simulator: the title Katana Island above four buttons: Start Live Activity, Toggle Sword Glint, Toggle Petals and End Live Activity">

## How it works

- **The app** (`IslandWidget/`): SwiftUI buttons that start, update and end the Live Activity with ActivityKit.
- **The widget extension** (`IslandWidgetExtension/`): draws the activity in every Dynamic Island size (compact, minimal and expanded) and on the Lock Screen, with the date.
- **Shared state:** `swordActive` and `petalsVisible`, sent from the app to the running activity.

## Run it

Open `IslandWidget/IslandWidget.xcodeproj` in Xcode, pick an iPhone with a Dynamic Island (iPhone 14 Pro or later, or its simulator), run, then press **Start Live Activity**.
