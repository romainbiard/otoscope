<p align="center"><img src="Otoscope/Sources/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="140" alt="Otoscope icon"></p>

# Otoscope

[![CI](https://github.com/romainbiard/otoscope/actions/workflows/ci.yml/badge.svg)](https://github.com/romainbiard/otoscope/actions/workflows/ci.yml)

An open source iOS app for Wi-Fi otoscopes that normally require the AIR-Look app.
No account, no tracking, no Internet access: the app only talks to the camera.

It is written in SwiftUI without any dependency, and was tested with the Xylla 1920P otoscope (6 LEDs, IP67).
Other models that work with AIR-Look may work too. If their network is not named `Enjoy-…`, change it in the settings.

> [!IMPORTANT]
> This is not a medical device. Do not use it to diagnose or treat a condition: see a health professional.
> The project is not affiliated with Xylla, AIR-Look or their manufacturers.

## Features

- Joins the camera's Wi-Fi network by itself, and reconnects when the signal comes back
- Live video with connection state, frame rate and battery level
- Photos and H.264 videos, saved to the gallery of the app and, unless you turn it off, to Photos
- Screen kept on while the video is live
- Rotation and mirroring, both remembered, and pinch to zoom up to ×5
- Settings to change the name of the Wi-Fi network, `Enjoy-…` by default
- English and French

## Getting started

You need Xcode (the app is built with version 27.3), [XcodeGen](https://github.com/yonaskolb/XcodeGen), an iPhone on iOS 17 or later,
and a paid Apple developer account, which the *Hotspot Configuration* capability requires.

```bash
brew install xcodegen
cd Otoscope
cp Config/Signing.local.example.xcconfig Config/Signing.local.xcconfig # then enter your team and bundle ID
xcodegen generate
open Otoscope.xcodeproj
```

Turn on the otoscope and open the app. iOS asks for access to the local network, then to join the `Enjoy-…` Wi-Fi.
You can also join that network from the Settings app.

> [!WARNING]
> When the iPhone is connected to Xcode over Wi-Fi, the debugger loses the app as soon as it joins the camera's network,
> and the app freezes on "Connecting…". Stop it in Xcode, then open it from its icon.

### Without an otoscope

Debug builds can simulate the camera. Add the `-demo-camera` launch argument to the scheme, and run in the simulator.

## Architecture

```
Otoscope/Sources
├── App            Entry point and composition root
├── Domain
│   ├── Models     Values and rules: frames, adjustments, battery, captures
│   └── Ports      Protocols that the domain needs others to implement
├── Data           Implementations: camera, Wi-Fi, files, Photos, video encoding
├── Presentation   SwiftUI views and the camera view model
└── Resources      Assets and translations
```

`Presentation` and `Data` both depend on `Domain`, never on each other. `AppDependencies` is the only place that
connects them. For simplicity, the domain uses `UIImage` as its picture type.

| To… | Look at |
|---|---|
| Add a setting | `AppSettings` and `SettingsScreen` |
| Support another camera | Implement `Camera`, then choose it in `AppDependencies` |
| Change the reconnection delays | `StreamMonitor` |
| Add a language | `Localizable.xcstrings` and `InfoPlist.xcstrings` |

The camera's protocol is described in [PROTOCOL.md](PROTOCOL.md).

## Contributing

Issues and pull requests are welcome, especially about other models and the unknown parts of the protocol.
Remove MAC addresses from what you share.

GitHub Actions runs the tests on every pull request. They include the network code, against a simulated camera.
To run them yourself, from the `Otoscope` folder:

```bash
xcodebuild test -project Otoscope.xcodeproj -scheme Otoscope -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Releasing

Every pull request merged into `main` goes to TestFlight once the tests pass. See [RELEASING.md](RELEASING.md).

## License

[MIT](LICENSE)
