# 🎬 Extra Player

<div align="center">

![Extra Player Logo](assets/icons/applogo.png)

**A powerful, feature-rich video & media player built with Flutter**

[![Flutter](https://img.shields.io/badge/Flutter-3.9.2-blue?style=flat-square&logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.9.2-00d4ff?style=flat-square&logo=dart)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Cross%20Platform-brightgreen?style=flat-square)](https://flutter.dev)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)](LICENSE)

[Features](#-features) • [Demo](#-demo) • [Installation](#-installation) • [Architecture](#-architecture) • [Contributing](#-contributing)

</div>

---

## 📋 Table of Contents

- [About](#-about)
- [Features](#-features)
- [Tech Stack](#-tech-stack)
- [Project Structure](#-project-structure)
- [Installation](#-installation)
- [Configuration](#-configuration)
- [Usage](#-usage)
- [Contributing](#-contributing)
- [License](#-license)

---

## 🎯 About

**Extra Player** is a modern, cross-platform video and media player application built with Flutter. It provides users with an intuitive interface for browsing, searching, downloading, and managing their favorite videos with advanced playback controls and customization options.

Designed for performance and user experience, Extra Player supports multiple platforms including Android, iOS, Windows, macOS, and Web.

---

## ⭐ Features

| Feature | Description | Status |
|---------|-------------|--------|
| 🎬 **Video Playback** | Advanced video player with custom controls | ✅ Complete |
| 📥 **Download Management** | Download and manage video files | ✅ Complete |
| 📚 **Video Library** | Organize and manage your video collection | ✅ Complete |
| 🔍 **Search Functionality** | Powerful search to find videos quickly | ✅ Complete |
| ⚙️ **Settings Panel** | Comprehensive customization options | ✅ Complete |
| 🌓 **Dark/Light Theme** | System-aware theme switching | ✅ Complete |
| 🔐 **Secure Storage** | Encrypted local storage for preferences | ✅ Complete |
| ❤️ **Favorites** | Save and organize favorite videos | ✅ Complete |
| 📋 **Playlists** | Create and manage custom playlists | ✅ Complete |
| 🔊 **Audio Control** | Advanced volume and audio management | ✅ Complete |
| 🔆 **Screen Brightness** | Quick brightness adjustment controls | ✅ Complete |
| 📱 **Device Detection** | Multi-platform device compatibility | ✅ Complete |
| 🎨 **Progress Indicators** | Smooth audio/video progress bar | ✅ Complete |
| 📸 **Gallery Integration** | Load and manage media from device gallery | ✅ Complete |
| 📤 **Share Functionality** | Share videos with other applications | ✅ Complete |
| 📡 **Network Detection** | Monitor and respond to network changes | ✅ Complete |
| 🛡️ **Permissions Handling** | Smart permission request management | ✅ Complete |
| 🎓 **Tutorial System** | Interactive in-app tutorial guidance | ✅ Complete |
| 🌍 **Internationalization** | Multi-language support with intl | ✅ Complete |
| 📢 **Ad Integration** | Google Mobile Ads support | ✅ Complete |
| 📹 **Video Editing** | Basic video editing capabilities | ✅ Complete |
| 💤 **Wakelock** | Prevent device from sleeping during playback | ✅ Complete |
| 🖼️ **Custom Fonts** | Beautiful typography with Google Fonts | ✅ Complete |

---

## 🛠️ Tech Stack

### Frontend
| Technology | Purpose | Version |
|-----------|---------|---------|
| **Flutter** | UI Framework | ^3.9.2 |
| **Dart** | Programming Language | ^3.9.2 |
| **BLoC** | State Management | 9.1.1 |
| **GetIt** | Service Locator | 9.2.0 |
| **GoRouter** | Navigation | 17.0.1 |

### Media & Video
| Technology | Purpose | Version |
|-----------|---------|---------|
| **media_kit** | Media Playback Engine | 1.2.6 |
| **media_kit_video** | Video Widget | 2.0.1 |
| **media_kit_libs_video** | Media Libraries | 1.0.7 |
| **video_editor** | Video Editing | 3.0.0 |
| **flutter_video_info** | Video Metadata | 1.3.3 |
| **video_player_android** | Android Video Support | - |

### Storage & Data
| Technology | Purpose | Version |
|-----------|---------|---------|
| **Hive** | Local NoSQL Database | 2.2.3 |
| **hive_flutter** | Flutter Integration | 1.1.0 |
| **flutter_secure_storage** | Encrypted Storage | 10.0.0 |
| **path_provider** | File Paths | 2.1.5 |

### UI Components
| Technology | Purpose | Version |
|-----------|---------|---------|
| **Material 3** | Design System | - |
| **google_fonts** | Typography | 6.3.3 |
| **flutter_svg** | SVG Support | 2.2.3 |
| **material_symbols_icons** | Icon System | 4.2892.0 |
| **cached_network_image** | Image Caching | 3.4.1 |
| **tutorial_coach_mark** | Tutorial Overlays | 1.2.9 |

### Device & System
| Technology | Purpose | Version |
|-----------|---------|---------|
| **permission_handler** | Permission Management | 12.0.1 |
| **connectivity_plus** | Network Monitoring | 7.0.0 |
| **device_info_plus** | Device Information | 12.3.0 |
| **screen_brightness** | Brightness Control | 2.1.7 |
| **volume_controller** | Audio Control | 3.4.1 |
| **wakelock_plus** | Keep Device Awake | 1.4.0 |
| **network_info_plus** | Network Details | 5.0.3 |
| **photo_manager** | Photo/Video Gallery | 3.8.3 |
| **gal** | Gallery Integration | 2.3.0 |

### Utilities
| Technology | Purpose | Version |
|-----------|---------|---------|
| **intl** | Internationalization | 0.19.0 |
| **share_plus** | File Sharing | 12.0.1 |
| **audio_video_progress_bar** | Progress Indicators | 2.0.3 |
| **equatable** | Value Equality | 2.0.7 |
| **window_manager** | Window Management | 0.5.1 |
| **google_mobile_ads** | Ad Integration | 7.0.0 |

### Development
| Technology | Purpose | Version |
|-----------|---------|---------|
| **flutter_launcher_icons** | App Icons | 0.13.1 |
| **flutter_lints** | Code Quality | 5.0.0 |

---

## 📁 Project Structure

```
extra_player/
├── assets/
│   ├── icons/
│   │   ├── app.png                 # App icon variants
│   │   └── applogo.png             # Main application logo
│   ├── fonts/                      # Custom fonts
│   ├── images/                     # Image assets
│   └── translations/               # Localization files
│
├── lib/
│   ├── main.dart                   # Application entry point
│   ├── app.dart                    # Root widget configuration
│   ├── app_runner.dart             # App runner utility
│   │
│   ├── core/
│   │   ├── config/
│   │   │   ├── routes/             # Navigation routes
│   │   │   └── theme/              # App theming (light/dark)
│   │   ├── constants/              # App constants
│   │   ├── services/
│   │   │   ├── service_locator.dart    # Dependency injection setup
│   │   │   └── secure_storage_service.dart # Secure encryption
│   │   ├── error/                  # Error handling
│   │   ├── utils/                  # Utility functions
│   │   └── widgets/                # Reusable widgets
│   │
│   ├── features/
│   │   ├── video_player/
│   │   │   ├── bloc/               # State management
│   │   │   ├── data/               # Data layer
│   │   │   ├── domain/             # Business logic
│   │   │   └── presentation/       # UI layer
│   │   │
│   │   ├── library/                # Video library management
│   │   │   ├── bloc/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   │
│   │   ├── download/               # Download management
│   │   │   ├── bloc/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   │
│   │   ├── search/                 # Search functionality
│   │   │   ├── bloc/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   │
│   │   └── settings/               # App settings
│   │       ├── bloc/
│   │       ├── data/
│   │       ├── domain/
│   │       └── presentation/
│   │
│   └── l10n/                       # Localization resources
│
├── android/                        # Android native code
│   ├── app/
│   ├── gradle/
│   ├── build.gradle.kts
│   ├── gradlew
│   └── settings.gradle.kts
│
├── ios/                            # iOS native code
│   ├── Runner/
│   └── Runner.xcodeproj
│
├── windows/                        # Windows native code
│   ├── CMakeLists.txt
│   └── runner/
│
├── macos/                          # macOS native code
│   ├── Runner/
│   └── Runner.xcodeproj
│
├── web/                            # Web platform assets
│   ├── index.html
│   └── manifest.json
│
├── test/                           # Unit and widget tests
│   └── widget_test.dart
│
├── pubspec.yaml                    # Package dependencies
├── analysis_options.yaml           # Code analysis rules
└── README.md                       # This file
```

---

## 🚀 Installation

### Prerequisites

Before you begin, ensure you have the following installed:

- **Flutter SDK** (3.9.2 or higher)
- **Dart SDK** (included with Flutter)
- **Visual Studio Code** or **Android Studio**
- **Android SDK** (for Android development)
- **Xcode** (for iOS development, macOS only)
- **Git** (for version control)

### Step-by-Step Installation

#### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/extra_player.git
cd extra_player
```

#### 2. Install Flutter Dependencies

```bash
flutter pub get
```

#### 3. Generate App Icons (Optional)

```bash
flutter pub run flutter_launcher_icons
```

#### 4. Configure Platform-Specific Settings

**For Android:**
- Update `android/local.properties` with your Android SDK path
- Configure `android/app/build.gradle.kts` as needed

**For iOS:**
- Open `ios/Runner.xcworkspace` in Xcode
- Update signing certificates and bundle identifiers

#### 5. Run the Application

```bash
# Run on connected device/emulator
flutter run

# Run in release mode (optimized)
flutter run --release

# Run on specific device
flutter devices                 # List available devices
flutter run -d <device_id>

# Run on web
flutter run -d web

# Run on Windows
flutter run -d windows
```

---

## ⚙️ Configuration

### 1. Google Mobile Ads Setup

Update your Google AdMob app ID and ad unit IDs in your code:

```dart
// In main.dart or configuration file
await MobileAds.instance.initialize();
```

### 2. Secure Storage Configuration

The app uses encrypted storage for sensitive data:

```dart
// Automatically configured in main.dart
final encryptionKey = await SecureStorageService.getEncryptionKey();
await Hive.openBox('favorites', encryptionCipher: HiveAesCipher(encryptionKey));
```

### 3. Device Permissions

The app requires the following permissions (configured in platform-specific settings):

**Android (AndroidManifest.xml):**
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.CHANGE_NETWORK_STATE" />
```

**iOS (Info.plist):**
```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Access your photo library to pick videos</string>
<key>NSCameraUsageDescription</key>
<string>Camera access for photos</string>
```

### 4. Localization

Add language support by updating `l10n/arb` files and generating localization code:

```bash
flutter gen-l10n
```

---

## 📱 Usage

### Basic Usage

1. **Browse Videos** - Navigate to the Library section to see all available videos
2. **Search** - Use the search feature to find specific videos
3. **Play Videos** - Tap any video to open the full-featured video player
4. **Download** - Save videos to your device for offline playback
5. **Create Playlists** - Organize videos into custom playlists
6. **Customize Settings** - Adjust playback options, appearance, and more

### Advanced Features

- **Secure Storage**: Your favorites and playlists are encrypted
- **Network Detection**: App responds to network changes intelligently
- **Wakelock**: Device stays awake during playback
- **Theme Switching**: Automatic dark/light theme based on system preference
- **Tutorial System**: Interactive guides for new users

---

## 🏗️ Architecture

This project follows **Clean Architecture** principles with the following layers:

### Architecture Overview

```
┌─────────────────────────────────────┐
│  Presentation Layer (UI)            │
│  - Screens, Widgets, BLoC           │
├─────────────────────────────────────┤
│  Domain Layer (Business Rules)      │
│  - Entities, Use Cases, Repositories│
├─────────────────────────────────────┤
│  Data Layer                         │
│  - Data Sources, Models, Repository │
│    Implementations                   │
├─────────────────────────────────────┤
│  Core Layer (Services & Utilities)  │
│  - Service Locator, Security,       │
│    Navigation, Theme                │
└─────────────────────────────────────┘
```

### State Management

The app uses **BLoC** (Business Logic Component) pattern for state management:

```dart
// Listening to state changes
BlocBuilder<VideoPlayerBloc, VideoPlayerState>(
  builder: (context, state) {
    // Build UI based on state
  },
)

// Triggering events
context.read<VideoPlayerBloc>().add(PlayVideoEvent());
```

### Dependency Injection

Uses **GetIt** service locator for dependency management:

```dart
// Register dependencies
getIt.registerSingleton<VideoRepository>(VideoRepositoryImpl());

// Use dependencies
final repo = getIt<VideoRepository>();
```

---

## 🧪 Testing

Run tests with Flutter:

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run specific test file
flutter test test/widget_test.dart
```

---

## 🔍 Code Quality

Lint your code with Flutter lints:

```bash
# Analyze code
flutter analyze

# Format code
dart format .

# Fix linting issues
dart fix --apply
```

---

## 📦 Build

### Android

```bash
# Debug build
flutter build apk

# Release build (optimized)
flutter build apk --release

# Build AAB for Google Play
flutter build appbundle --release
```

### iOS

```bash
# Build for iOS device
flutter build ios

# Build for iOS Simulator
flutter build ios --simulator
```

### Windows

```bash
# Build Windows release
flutter build windows --release
```

### Web

```bash
# Build for web
flutter build web --release
```

---

## 🐛 Troubleshooting

### Common Issues

**Issue: `Flutter not found`**
```bash
# Add Flutter to PATH or use full path to flutter binary
export PATH="$PATH:`flutter/bin`"
```

**Issue: `Android SDK not found`**
```bash
# Configure Android SDK path
flutter config --android-sdk /path/to/android-sdk
```

**Issue: `Gradle build fails`**
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

**Issue: `Permission errors on iOS`**
```bash
# Update pod dependencies
cd ios
pod install --repo-update
cd ..
flutter run
```

---

## 📄 Project Files Overview

| File/Folder | Purpose |
|-------------|---------|
| `pubspec.yaml` | Package dependencies and configuration |
| `analysis_options.yaml` | Code quality and linting rules |
| `lib/main.dart` | Application entry point and initialization |
| `lib/app.dart` | Root widget and theme configuration |
| `android/app/build.gradle.kts` | Android app configuration |
| `ios/Runner.xcodeproj` | iOS app configuration |
| `windows/CMakeLists.txt` | Windows build configuration |
| `.github/workflows/` | CI/CD pipeline (if available) |

---

## 🤝 Contributing

We welcome contributions! Here's how to get started:

1. **Fork the Repository**
```bash
git clone https://github.com/yourusername/extra_player.git
```

2. **Create a Feature Branch**
```bash
git checkout -b feature/your-feature-name
```

3. **Make Your Changes**
- Write clean, well-documented code
- Follow the existing code style
- Run `flutter analyze` and `flutter test`

4. **Commit Your Changes**
```bash
git commit -m "Add: Your feature description"
```

5. **Push to Your Fork**
```bash
git push origin feature/your-feature-name
```

6. **Create a Pull Request**
- Describe your changes in detail
- Reference any related issues

### Contributing Guidelines

- Follow Dart code style guidelines
- Write meaningful commit messages
- Add tests for new functionality
- Update documentation as needed
- Keep commits atomic and logical

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 📞 Support

For support, email me at: support@extraplayer.com

Or open an issue on GitHub: [Issues](https://github.com/yourusername/extra_player/issues)

---

## 🙏 Acknowledgments

- **Flutter Team** - Amazing framework and documentation
- **media_kit** - Powerful media playback library
- **BLoC Library** - State management pattern
- **GetIt** - Service locator package
- All open-source contributors

---

## 📈 Project Stats

- **Language**: Dart
- **Framework**: Flutter
- **Platforms**: Android, iOS, Windows, macOS, Web
- **Minimum SDK**: Flutter 3.9.2+
- **Code Style**: Dart lints
- **Architecture**: Clean Architecture + BLoC

---

<div align="center">

**Made with ❤️ by Bishwa**

⭐ If you found this project helpful, please consider giving it a star!

[GitHub](https://github.com/yourusername/extra_player) • [Website](https://extraplayer.com) • [Email](mailto:support@extraplayer.com)

</div>
