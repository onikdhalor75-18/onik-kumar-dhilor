# ONIK KUMAR DHILOR (Android starter)

A free, offline-first Flutter starter for learning German with English/Hindi explanations.

## Included
- A1, A2, B1, B2 and C1 learning-path sections with sample lessons
- English + Hindi explanations (switch from the top-right menu)
- German text-to-speech pronunciation (device TTS)
- Speech recognition input (device speech service; availability varies by phone/language pack)
- Guided offline tutor replies
- Multiple-choice quiz
- Local lesson progress saved on the phone

## Important honest limitations
This starter does **not** contain a full generative AI model. The tutor uses offline guided replies so it can work without a paid API. Real open-ended AI chat generally requires either a compatible on-device model (large download and device requirements) or an online AI provider; free tiers and limits can change. No subscription or API key is required for the included features.

The A1–C1 pathway is included, but this starter has sample lessons rather than a complete exam-preparation curriculum.

## Build an Android APK
1. Install Flutter SDK and Android Studio on a computer.
2. In a terminal, run `flutter create deutsch_ai_tutor`.
3. Replace the generated `pubspec.yaml` and `lib/main.dart` with the files in this package.
4. Run `flutter pub get`.
5. Connect your Android phone with USB debugging enabled, then run `flutter run`.
6. To build an APK: `flutter build apk --release`. The APK is created at `build/app/outputs/flutter-apk/app-release.apk`.

For microphone speech recognition, Android may request microphone permission. Test TTS and speech recognition on your device. The plugin packages manage their own platform integration; if Android permission prompts do not appear, follow the package setup instructions for `speech_to_text`.

## Free tools
Flutter, Dart, SharedPreferences, flutter_tts and speech_to_text are open-source packages. You can build and run this project without a subscription.
