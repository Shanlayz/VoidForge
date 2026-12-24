<div align="center">

<img src="Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png" alt="Void Widgets app icon" width="80">

# VoidForge

**Void Widgets** for iOS 17 and later · SwiftUI · WidgetKit

[Build locally](#build-locally) · [Widget extension](Sources/Widgets/VoidWidgets.swift) · [Simulator checks](.github/workflows/ios-simulator.yml)

</div>

VoidForge is the native iOS project behind **Void Widgets**. Preview a design in the app, choose an accent color, then add it to your Home Screen. Each widget can follow the app’s accent or use its own.

| Widget | Size | Display |
| :--- | :--- | :--- |
| Dot Clock | Small | Hours and minutes in dot-matrix digits |
| Morse Clock | Small | Time encoded as dots and dashes |
| Modern Weather Calendar | Medium | Current time, local conditions and the week ahead |

## Build locally

Use a Mac with Xcode, an iOS 17 or newer simulator and [XcodeGen](https://github.com/yonaskolb/XcodeGen). From the repository root:

```sh
xcodegen generate --spec project.yml
open VoidForge.xcodeproj
```

Select the **VoidForge** scheme, choose an iPhone simulator and run the app. On the Home Screen, open the widget gallery and search for **Void Widgets**. Choose **Dot Clock** to try a widget without setting up weather.

For a device build, use your own signing team and bundle identifiers. The app and widget extension need the same App Group in [project.yml](project.yml) and the [shared stores](Sources/Shared).

## How the widgets stay in sync

- [Shared views](Sources/Shared/VoidWidgetView.swift) draw the previews and Home Screen widgets.
- [The timeline provider](Sources/Widgets/VoidWidgets.swift) builds entries at one-minute intervals. iOS schedules the actual refreshes.
- [Weather storage](Sources/Shared/VoidWeather.swift) caches forecasts from [Open-Meteo](https://open-meteo.com/). Local weather uses the device’s coordinates with location permission.

See the [time formatting tests](Tests/Unit/VoidTimeTests.swift) and [Home Screen walkthrough](tests/ios-home-screen.yaml). For the larger Expo widget collection, see [WidGetEm](https://github.com/Shanlayz/WidGetEm).
