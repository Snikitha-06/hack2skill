# 🥗 NutriSense AI

**AI-powered nutrition tracking for Indian users** — built with Flutter & Google Gemini 1.5 Flash.

> 🏆 Hackathon-ready mobile app that tracks food intake via Voice, Camera, and Text — supporting 10 Indian languages.

---

## ✨ Features

### 🎙️ Voice Logging (10 Languages)
- Speak your meals in English, Hindi, Hinglish, Tamil, Telugu, Bengali, Marathi, Gujarati, Kannada, or Malayalam
- AI extracts food items and calculates nutrition from natural speech
- Animated pulsing mic with real-time transcription

### 📸 Snap & Know (Photo Recognition)
- Take a photo or pick from gallery
- Gemini Vision identifies food items (including thalis & mixed plates)
- Portion estimation from visual cues

### ✍️ Describe Mode
- Type what you ate in any language
- AI identifies food and returns detailed nutrition
- Tappable example chips for quick input

### 📊 Smart Dashboard
- Real-time calorie tracking with progress bar
- Macro breakdown (Protein, Carbs, Fats, Fiber)
- AI-powered health insights based on daily meals
- Recent meals at a glance

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter 3.10+ (Dart, null-safe) |
| AI Engine | Google Gemini 1.5 Flash |
| Backend | Firebase (Auth, Firestore, Storage) |
| Voice | speech_to_text + flutter_tts |
| Camera | image_picker |
| Design | Material Design 3, Google Fonts (Poppins) |
| Charts | fl_chart |

---

## 📁 Project Structure

```
nutrisense_ai/
├── pubspec.yaml
├── README.md
├── lib/
│   ├── main.dart                    # App entry point
│   ├── config/
│   │   ├── api_keys.dart            # API key configuration
│   │   └── app_theme.dart           # Design system (colors, fonts, shadows)
│   ├── models/
│   │   └── food_item.dart           # FoodItem + NutritionSummary models
│   ├── services/
│   │   ├── gemini_service.dart      # Gemini AI (text, vision, describe, insights)
│   │   ├── voice_service.dart       # Speech-to-text + TTS
│   │   └── firebase_service.dart    # Firestore + local fallback
│   ├── screens/
│   │   ├── home_screen.dart         # Dashboard with action cards
│   │   ├── voice_log_screen.dart    # Voice logging with 10 languages
│   │   ├── camera_screen.dart       # Photo food recognition
│   │   └── describe_screen.dart     # Text-based food identification
│   └── widgets/
│       ├── food_card.dart           # Rich food item card
│       └── nutrition_summary_card.dart  # Gradient nutrition overview
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.10+
- Android Studio / VS Code
- A Google Gemini API key

### Setup

1. **Clone the repo**
   ```bash
   git clone <repo-url>
   cd nutrisense_ai
   ```

2. **Add your Gemini API key**
   Edit `lib/config/api_keys.dart`:
   ```dart
   static const String geminiApiKey = 'YOUR_ACTUAL_KEY_HERE';
   ```
   Get a key at: https://aistudio.google.com/app/apikey

3. **Configure Firebase** (optional for hackathon demo)
   - Create a Firebase project at https://console.firebase.google.com
   - Add Android/iOS apps and download config files
   - Without Firebase, the app uses local SharedPreferences storage

4. **Install dependencies**
   ```bash
   flutter pub get
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

---

## 🎨 Design System

| Token | Value |
|-------|-------|
| Primary | `#4CAF50` (Green) |
| Primary Dark | `#2E7D32` |
| Accent | `#FF9800` (Orange) |
| Background | `#F5F7FA` |
| Text Primary | `#212121` |
| Text Secondary | `#757575` |
| Font | Poppins (all weights) |
| Border Radius | 12-16px |
| Card Shadow | 10px blur, 8% opacity |

---

## 🧠 AI Capabilities

The app uses **Gemini 1.5 Flash** with carefully crafted prompts:

- **Food Extraction**: Converts natural speech → structured nutrition JSON
- **Image Analysis**: Identifies multiple food items from photos
- **Describe Mode**: Text description → food identification
- **Health Insights**: Personalized 2-3 sentence daily tips

All nutrition values use the **Indian Food Composition Table (IFCT)** with sensible defaults for common Indian foods.

---

## 📱 Android Permissions

Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
```

## 🍎 iOS Permissions

Add to `ios/Runner/Info.plist`:
```xml
<key>NSMicrophoneUsageDescription</key>
<string>NutriSense AI needs microphone access for voice logging</string>
<key>NSCameraUsageDescription</key>
<string>NutriSense AI needs camera access to photograph food</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>NutriSense AI needs photo library access to select food images</string>
<key>NSSpeechRecognitionUsageDescription</key>
<string>NutriSense AI uses speech recognition for voice food logging</string>
```

---

## 📄 License

MIT License — Built for hackathon demonstration purposes.
