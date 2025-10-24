# MobileFast - Setup Guide

This guide will help you set up the MobileFast project in Xcode.

## Prerequisites

- macOS Sonoma 14.0 or later
- Xcode 15.0 or later
- iOS 17.0+ deployment target
- An Apple Developer account (for device testing)

## Project Setup

### Option 1: Create Xcode Project (Recommended)

1. **Open Xcode**
   - Launch Xcode 15 or later

2. **Create a new Project**
   - File → New → Project
   - Choose "iOS" → "App"
   - Click "Next"

3. **Configure the Project**
   - Product Name: `MobileFast`
   - Team: Select your Apple Developer team
   - Organization Identifier: `com.yourcompany` (or your identifier)
   - Bundle Identifier: Will be auto-generated as `com.yourcompany.MobileFast`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **None** (we're using UserDefaults)
   - Uncheck "Include Tests" (we'll add our own)
   - Click "Next"

4. **Choose a Location**
   - Navigate to the parent directory of this project
   - Save the project

5. **Replace Default Files**
   ```bash
   # Remove the default ContentView.swift and App file
   # Copy the files from MobileFast/MobileFast/ to your new project
   ```

### Option 2: Manual Xcode Project Creation

If you prefer to set up everything manually:

1. **Create Xcode Project** as described in Option 1

2. **Add All Source Files**
   - Right-click on the MobileFast folder in Project Navigator
   - Choose "Add Files to MobileFast"
   - Navigate to each directory and add files:
     - `Models/FastingSession.swift`
     - `Managers/FastingManager.swift`
     - `Managers/HealthKitManager.swift`
     - `Views/ContentView.swift`
     - `Views/ProgressRingView.swift`
     - `Views/HistoryView.swift`
     - `Resources/Colors.swift`
   - Ensure "Copy items if needed" is checked
   - Click "Add"

3. **Add Widget Extension**
   - File → New → Target
   - Choose "Widget Extension"
   - Product Name: `MobileFastWidget`
   - Click "Finish"
   - When asked about activating scheme, click "Activate"
   - Add `FastingProgressWidget.swift` to the widget target
   - Remove the default widget files

4. **Add Test Target**
   - File → New → Target
   - Choose "Unit Testing Bundle"
   - Product Name: `MobileFastTests`
   - Click "Finish"
   - Add `FastingManagerTests.swift` to the test target

## Project Configuration

### 1. Update Info.plist

Replace the default Info.plist with the one provided, or add these keys:

```xml
<key>NSHealthShareUsageDescription</key>
<string>MobileFast would like to access HealthKit to read your health data and provide better fasting insights.</string>
<key>NSHealthUpdateUsageDescription</key>
<string>MobileFast would like to save your fasting sessions to HealthKit.</string>
```

### 2. Enable HealthKit Capability

1. Select the project in Project Navigator
2. Select the "MobileFast" target
3. Go to "Signing & Capabilities" tab
4. Click "+ Capability"
5. Search for and add "HealthKit"

### 3. Enable App Groups (for Widget Support)

1. In "Signing & Capabilities" tab
2. Click "+ Capability"
3. Add "App Groups"
4. Create a new app group: `group.com.yourcompany.MobileFast`
5. Repeat for the Widget target

### 4. Configure Widget Extension

1. Select "MobileFastWidget" target
2. Ensure it has the same App Group configured
3. Set deployment target to iOS 17.0+

### 5. Update Bundle Identifiers

- Main App: `com.yourcompany.MobileFast`
- Widget: `com.yourcompany.MobileFast.MobileFastWidget`

## Build Settings

Ensure these settings are configured:

### Main App Target

- **Deployment Target**: iOS 17.0
- **Swift Language Version**: Swift 5
- **Enable Bitcode**: No
- **Build Active Architecture Only**: Yes (for Debug)

### Widget Target

- **Deployment Target**: iOS 17.0
- **Swift Language Version**: Swift 5

## Running the Project

### On Simulator

1. Select a simulator (iPhone 15 Pro recommended)
2. Press ⌘R or click the Run button
3. The app should launch in the simulator

### On Device

1. Connect your iOS device
2. Select your device from the scheme selector
3. Ensure your device is registered in your Apple Developer account
4. Press ⌘R to build and run

### Testing Widgets

To test widgets:

1. Run the main app first to create some data
2. Long-press on the home screen
3. Tap the "+" button in the top-left corner
4. Search for "MobileFast"
5. Select your desired widget size
6. Add to home screen

For Lock Screen widgets (iOS 16+):
1. Lock your device
2. Long-press on the lock screen
3. Tap "Customize"
4. Add MobileFast widgets

## Troubleshooting

### Build Errors

**"Cannot find type 'FastingSession' in scope"**
- Ensure all files are added to the correct target
- Check target membership in File Inspector

**"No such module 'WidgetKit'"**
- Ensure deployment target is iOS 14.0 or later
- Clean build folder (Shift + ⌘K) and rebuild

**"Missing required module 'HealthKit'"**
- Ensure HealthKit capability is enabled
- Check that HealthKit framework is linked

### Runtime Issues

**Widget not updating**
- Ensure App Group is configured correctly
- Verify both app and widget use the same App Group identifier

**HealthKit not working**
- Check Info.plist has health usage descriptions
- Verify HealthKit capability is enabled
- Test on a real device (HealthKit doesn't work on simulator)

### Code Signing Issues

**"Failed to create provisioning profile"**
- Ensure you're logged into Xcode with your Apple ID
- Check your team selection in Signing & Capabilities
- Try automatic signing first

## File Structure

After setup, your project should look like this:

```
MobileFast.xcodeproj
MobileFast/
├── MobileFast/
│   ├── MobileFastApp.swift
│   ├── Info.plist
│   ├── Models/
│   │   └── FastingSession.swift
│   ├── Views/
│   │   ├── ContentView.swift
│   │   ├── ProgressRingView.swift
│   │   └── HistoryView.swift
│   ├── Managers/
│   │   ├── FastingManager.swift
│   │   └── HealthKitManager.swift
│   └── Resources/
│       └── Colors.swift
├── MobileFastWidget/
│   ├── FastingProgressWidget.swift
│   └── Info.plist
└── MobileFastTests/
    └── FastingManagerTests.swift
```

## Next Steps

1. **Customize Bundle Identifier**: Update to your organization's identifier
2. **Add App Icons**: Design and add app icons in Assets.xcassets
3. **Configure Launch Screen**: Customize launch screen if desired
4. **Test on Device**: Build and test on a physical device
5. **Run Unit Tests**: Press ⌘U to run the test suite

## App Groups Configuration (Important)

To share data between the app and widget:

1. **Create UserDefaults with App Group**

   In FastingManager.swift, update UserDefaults initialization:

   ```swift
   private let userDefaults = UserDefaults(suiteName: "group.com.yourcompany.MobileFast")
   ```

2. **Update Widget Provider**

   In FastingProgressWidget.swift, update loadCurrentSession():

   ```swift
   private func loadCurrentSession() -> FastingSession? {
       guard let defaults = UserDefaults(suiteName: "group.com.yourcompany.MobileFast"),
             let data = defaults.data(forKey: "currentFastingSession"),
             let session = try? JSONDecoder().decode(FastingSession.self, from: data) else {
           return nil
       }
       return session
   }
   ```

## Resources

- [Apple SwiftUI Documentation](https://developer.apple.com/documentation/swiftui)
- [WidgetKit Documentation](https://developer.apple.com/documentation/widgetkit)
- [HealthKit Documentation](https://developer.apple.com/documentation/healthkit)
- [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)

## Support

For issues or questions about the project setup:
1. Check the Troubleshooting section above
2. Review the README.md for feature documentation
3. Consult Apple's official documentation

---

Happy Coding!
