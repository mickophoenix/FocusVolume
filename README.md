# FocusVolume

A small native macOS app that changes the Mac's output volume when a selected Focus mode is enabled.

## Requirements

- macOS 14 Sonoma or later
- Xcode 15 or later
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)

## Build

Install XcodeGen and generate the Xcode project:

```bash
brew install xcodegen
xcodegen generate
open FocusVolume.xcodeproj
```

In Xcode, select the **FocusVolume** scheme and run it. Set an Apple Development Team in Signing & Capabilities if Xcode asks for one. For a local build, automatic signing is usually sufficient.

## Configure a Focus

1. Launch FocusVolume once.
2. Open **System Settings → Focus**.
3. Select a Focus mode, then choose **Add Filter**.
4. Select **FocusVolume** and set **Output volume (%)** to the desired percentage (for example, `20`).
5. Repeat for each Focus mode that should have its own volume level.

The `SetFocusFilterIntent` is part of the main macOS app target. Its App Intents metadata is generated into the app bundle so macOS can discover it in the Focus Filters picker. When a Focus filter is enabled, macOS calls `FocusVolumeFocusFilter.perform()`, which applies the configured percentage through Core Audio.

## Behavior and limitations

- A Focus mode must have the FocusVolume filter added to it. The app does not monitor every system Focus change globally.
- The volume parameter is optional. When macOS deactivates a Focus filter, the parameter returns to its default (`nil`), and this first version deliberately makes no volume change. The last applied volume remains until another Focus filter or the user changes it.
- The **Quick volume test** in the app lets you confirm that the currently selected output device supports software volume control.
- Some HDMI, AirPlay, USB, virtual, or other audio devices don't expose an adjustable master-volume property. Core Audio reports an error for those devices; try the built-in speakers or another output device.
- This first version changes the system output device's master volume, not an individual app's volume.

## Project layout

```text
Config/
  FocusVolume.entitlements
Sources/
  App/
    FocusVolumeApp.swift
    ContentView.swift
    FocusVolumeFocusFilter.swift
  Shared/
    OutputVolumeController.swift
project.yml
```

## Signing and distribution

The project is configured for local development with App Sandbox enabled. To distribute the app to other Macs, configure your Apple Developer Team, sign the app, and notarize the resulting app bundle. This repository does not include a signed binary.
