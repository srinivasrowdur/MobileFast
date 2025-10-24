# MobileFast - Intermittent Fasting Tracker

A beautifully designed iOS app for tracking intermittent fasting sessions, built with SwiftUI following Apple Design Award guidelines.

## Features

### Core Functionality
- **Start/Stop Fasting Sessions**: Easily begin and end fasting periods with intuitive controls
- **Progress Tracking**: Beautiful animated progress ring showing real-time fasting progress
- **Session History**: Complete history of all fasting sessions with detailed statistics
- **Multiple Fasting Goals**: Support for 12, 16:8, 18, and 24-hour fasting protocols
- **Home Screen Widgets**: Track your progress right from your home screen and lock screen

### Design Excellence
- **Accessibility First**: Full VoiceOver support, Dynamic Type, and accessibility labels
- **Dark/Light Mode**: Seamless adaptation to system appearance
- **Haptic Feedback**: Tactile feedback for key interactions
- **Fluid Animations**: Smooth, delightful animations throughout the app
- **Modern UI**: Clean, intuitive interface following iOS design guidelines

### Advanced Features
- **HealthKit Integration**: Optional integration to log fasting data to Apple Health
- **Statistics Dashboard**: Track total fasts, streaks, and personal records
- **Weekly Charts**: Visual representation of fasting patterns
- **Widget Support**: Multiple widget sizes including lock screen widgets

## Project Structure

```
MobileFast/
├── MobileFast/                      # Main app target
│   ├── Models/
│   │   └── FastingSession.swift     # Data model for fasting sessions
│   ├── Views/
│   │   ├── ContentView.swift        # Main app view with tabs
│   │   ├── ProgressRingView.swift   # Animated progress ring component
│   │   └── HistoryView.swift        # History and statistics views
│   ├── Managers/
│   │   ├── FastingManager.swift     # Business logic and state management
│   │   └── HealthKitManager.swift   # HealthKit integration
│   ├── MobileFastApp.swift          # App entry point
│   └── Info.plist                   # App configuration
├── MobileFastWidget/                # Widget extension
│   └── FastingProgressWidget.swift  # Home screen widgets
└── MobileFastTests/                 # Unit tests
    └── FastingManagerTests.swift    # Test suite
```

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## Building the Project

### Using Xcode

1. Open the project:
   ```bash
   cd MobileFast
   open MobileFast.xcodeproj  # If you have created the Xcode project
   ```

2. Select your target device or simulator

3. Build and run (⌘R)

### Manual Setup

If you don't have an Xcode project file yet, you can create one:

1. Open Xcode
2. Create a new iOS App project
3. Name it "MobileFast"
4. Choose SwiftUI for Interface and Swift for Language
5. Copy the source files into the appropriate locations in your project
6. Add the Widget Extension:
   - File → New → Target
   - Choose "Widget Extension"
   - Name it "MobileFastWidget"
   - Copy FastingProgressWidget.swift to the widget target

## Key Features Implementation

### Fasting Session Model
The `FastingSession` struct represents a fasting period with:
- Start and end times
- Fasting goal (12, 16, 18, 24 hours)
- Computed properties for progress, duration, and goal achievement

### Fasting Manager
`FastingManager` is an `ObservableObject` that:
- Manages current and historical sessions
- Persists data using UserDefaults
- Provides statistics calculations
- Integrates with WidgetKit for widget updates
- Handles haptic feedback

### Progress Ring View
A custom SwiftUI view featuring:
- Animated circular progress indicator
- Gradient color schemes that adapt to progress
- Accessibility support
- Smooth spring animations

### Widget Support
Comprehensive widget implementation including:
- System Small, Medium, and Large widgets
- Lock Screen widgets (Circular, Rectangular, Inline)
- Real-time progress updates
- Graceful handling of no active session

### HealthKit Integration
Optional HealthKit support that:
- Requests appropriate permissions
- Logs fasting sessions to Health app
- Respects user privacy

## Accessibility Features

- **VoiceOver**: All UI elements properly labeled with accessibility hints
- **Dynamic Type**: Text scales appropriately with user preferences
- **Color Contrast**: Meets WCAG guidelines for color contrast
- **Haptic Feedback**: Provides tactile confirmation for actions
- **Reduce Motion**: Respects system animation preferences

## Design Principles

Following Apple Design Award guidelines:

1. **Inclusivity**: Accessible to all users regardless of abilities
2. **Delight**: Smooth animations and satisfying interactions
3. **Interaction**: Intuitive gestures and clear affordances
4. **Visual Design**: Clean, modern aesthetic with purposeful use of color
5. **Innovation**: Creative use of widgets and real-time updates

## Testing

Unit tests are provided for core functionality:

```swift
// Run tests in Xcode with ⌘U
// Or from command line:
xcodebuild test -scheme MobileFast -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

## Privacy

MobileFast respects user privacy:
- All data stored locally on device
- HealthKit integration is completely optional
- No analytics or tracking
- No network requests

## Future Enhancements

Potential improvements:
- iCloud sync across devices
- Custom fasting goals
- Reminders and notifications
- Water intake tracking
- Export data to CSV
- Complications for Apple Watch
- iPad optimization

## License

This project is provided as a sample implementation. Feel free to use and modify as needed.

## Credits

Created with SwiftUI and designed following Apple's Human Interface Guidelines.

---

**Note**: This is a demonstration project showcasing modern iOS development practices, SwiftUI capabilities, and adherence to Apple Design Award principles. The app emphasizes user experience, accessibility, and visual polish.
