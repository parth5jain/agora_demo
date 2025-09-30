# Agora Demo - Flutter Video Calling App

A Flutter application demonstrating video calling capabilities using the Agora SDK with user authentication, REST API integration, and offline caching.

## 🚀 Features

- **🔐 Authentication**: Login with validation and mock authentication
- **📹 Video Calling**: One-to-one video calls with local and remote streams
- **🎤 Audio/Video Controls**: Mute/unmute audio and enable/disable video
- **📺 Screen Sharing**: Screen sharing during video calls
- **👥 User Management**: User list with REST API and offline caching
- **💾 Offline Support**: Hive-based caching for offline functionality

## 🛠️ Tech Stack

- **Framework**: Flutter 3.29.0
- **State Management**: BLoC/Cubit
- **Video SDK**: Agora RTC Engine
- **Networking**: Chopper HTTP client
- **Caching**: Hive
- **Architecture**: Clean Architecture

## 🔧 Getting Started

### Prerequisites
- Flutter SDK 3.7.0+
- Agora Developer Account

### Installation

1. **Clone and install dependencies**
   ```bash
   git clone <repository-url>
   cd agora_demo
   flutter pub get
   ```

2. **Generate code**
   ```bash
   flutter packages pub run build_runner build
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## 🎯 Agora SDK Setup

### 1. Get Agora App ID
1. Visit [Agora Console](https://console.agora.io/)
2. Create account and project
3. Copy your App ID

### 2. Configure App ID

**Update these files with your App ID:**
- `lib/core/constants/app_constants.dart`
- `android/app/src/main/AndroidManifest.xml`
- `ios/Runner/Info.plist`

**Android** (`android/app/src/main/AndroidManifest.xml`)
```xml
<meta-data
    android:name="io.agora.rtc.APP_ID"
    android:value="YOUR_ACTUAL_APP_ID" />
```

**iOS** (`ios/Runner/Info.plist`)
```xml
<key>io.agora.rtc.APP_ID</key>
<string>YOUR_ACTUAL_APP_ID</string>
```

## 🧪 Testing

### Demo Credentials
- **Email**: `demo@example.com` | **Password**: `password123`
- **Email**: `test@test.com` | **Password**: `123456`
- **Email**: `admin@admin.com` | **Password**: `admin123`

### Testing Steps
1. Run the app and grant camera/microphone permissions
2. Login with demo credentials
3. Test video calls, mute/unmute, and screen sharing

## 📁 Project Structure

```
lib/
├── core/                    # Core functionality
├── features/               # Feature modules
│   ├── auth/              # Authentication
│   ├── user_list/         # User management
│   └── video_call/        # Video calling
├── shared/                # Shared resources
└── main.dart              # App entry point
```

## 🔧 Development

### Code Generation
```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

### Building for Production
```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

## 📝 Notes

- Agora provides free minutes for testing
- Never commit your actual App ID to public repositories
- Use the same App ID for both Android and iOS in development

## 🔗 Resources

- [Agora Flutter SDK](https://docs.agora.io/en/video-calling/get-started/get-started-sdk?platform=flutter)
- [Agora Console](https://console.agora.io/)
- [Flutter Documentation](https://docs.flutter.dev/)