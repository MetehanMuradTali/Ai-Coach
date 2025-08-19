## AI Mentor (ai_coach)

Akıllı çalışma planı ve etüt takvimi oluşturan, Firebase ve Google Gemini (Vertex AI) entegreli Flutter uygulaması.

Smart study-plan and session scheduler built with Flutter, integrated with Firebase and Google Gemini (Vertex AI).

---

### Özellikler (TR)

- **Kimlik Doğrulama**: E‑posta/şifre ile kayıt ve giriş (Firebase Auth)
- **Profil ve Veri Saklama**: Kullanıcı profili, görevler, çalışma aralıkları (Cloud Firestore)
- **AI Çalışma Planı**: Kullanıcı verilerinden kişiselleştirilmiş haftalık takvim üretimi (Gemini 2.5 Flash)
- **Sohbet Destekli Öğrenme**: Her oturum için “AI ile Öğren” kısa özet/konu anlatımı (ChatBot)
- **BLoC Durum Yönetimi**: Sunum katmanında `flutter_bloc`
- **Masaüstü Desteği**: Windows için sabit boyutlu pencere (`window_manager`)

### Features (EN)

- **Authentication**: Sign up / sign in via email & password (Firebase Auth)
- **Profile & Storage**: User profile, tasks, and availability (Cloud Firestore)
- **AI Study Plan**: Personalized weekly schedule generated from user inputs (Gemini 2.5 Flash)
- **Chat-assisted Learning**: “Learn with AI” for per‑session explanations (ChatBot)
- **BLoC State Management**: `flutter_bloc` in the presentation layer
- **Desktop Support**: Fixed-size window on Windows (`window_manager`)

---

### Teknolojiler (TR)

- Flutter (Dart ^3.5.4)
- Firebase: Auth, Cloud Firestore
- Google Vertex AI (Gemini 2.5 Flash) via `firebase_ai` / `firebase_vertexai`
- State: `flutter_bloc`, `bloc`, `equatable`

### Tech Stack (EN)

- Flutter (Dart ^3.5.4)
- Firebase: Auth, Cloud Firestore
- Google Vertex AI (Gemini 2.5 Flash) via `firebase_ai` / `firebase_vertexai`
- State: `flutter_bloc`, `bloc`, `equatable`

---

### Mimari ve Klasör Yapısı (TR)

Katmanlı (Clean-ish) mimari:

- `production/presentation`: UI (Pages, Widgets) + BLoC
- `production/domain`: Entities, Use Cases, Repo Arayüzleri
- `production/data`: Repositories, Data Sources (Firebase), Modeller
- `config`: Tema, renkler, metinler, sabitler
- `core`: Ortak util ve ağ sarmalayıcıları

```
lib/
  main.dart                        # Uygulama girişi, rotalar
  firebase_options.dart            # FlutterFire yapılandırması
  production/
    presentation/
      pages/
        auth_page/                 # Giriş/Kayıt
        main/                      # Ana ekran, yönlendirme
        question_page/             # Soru akışı (görevler/uygunluk/oturum)
        ai_page/                   # AI planı + ChatBot
      bloc/user_bloc/              # Kullanıcı BLoC (auth, profil)
    domain/
      entities/, use_cases/, repo_interfaces/
    data/
      data_sources/fb_api.dart     # Firebase Auth/Firestore API
      repositories/user_repository.dart
      models/user_model.dart
  config/
    materials/ (colors, themes, paddings)
    variables/ (strings, doubles)
assets/images/                     # Görseller
```

### Architecture & Structure (EN)

Layered (clean-ish) architecture:

- `production/presentation`: UI (Pages, Widgets) + BLoC
- `production/domain`: Entities, Use Cases, Repo Interfaces
- `production/data`: Repositories, Data Sources (Firebase), Models
- `config`: Theme, colors, texts, constants
- `core`: Shared utils and network wrappers

---

### Ekranlar ve Rotalar (TR)

- `/auth` → `AuthPage`: Giriş/Kayıt, kullanıcı adı ve e‑posta doğrulamaları
- `/main` → `MainPage`: Girişten sonra merkez; Soru akışına/AI sayfasına yönlendirme
- `/question` → `QuestionPage`: Görevler, haftalık uygunluk, etüt ayarları toplama
- `/ai` → `AiPage`: Gemini ile çalışma planı üretimi ve ChatBot

### Screens & Routes (EN)

- `/auth` → `AuthPage`: Sign up/in with validations
- `/main` → `MainPage`: Hub page; navigate to questions/AI
- `/question` → `QuestionPage`: Gather tasks, weekly availability, session prefs
- `/ai` → `AiPage`: Generate schedule with Gemini and ChatBot

---

### Kurulum (TR)

Önkoşullar:

- Flutter SDK (Dart ^3.5.4 destekli sürüm; örn. Flutter 3.24.x)
- Bir Firebase projesi (Auth, Firestore, Vertex AI erişimi)

Adımlar:

1. Bağımlılıklar

```
flutter pub get
```

2. Firebase yapılandırması

- `flutterfire configure` çalıştırın ve platform(lar)ınızı seçin.
- Android için `android/app/google-services.json`, iOS/macOS için `GoogleService-Info.plist` ekleyin.
- Bu repo `lib/firebase_options.dart` içerir; kendi projenize göre güncelleyin.
- Firebase Konsolu’nda şunları etkinleştirin:
  - Authentication → Email/Password
  - Firestore Database → Kurallarınızı geliştirme için uygun şekilde ayarlayın
  - Vertex AI / Generative AI erişimi → Projenizde etkin olmalı

3. Desktop (opsiyonel)

```
flutter config --enable-windows-desktop
```

4. Çalıştırma

```
flutter run -d windows   # veya -d chrome / -d android
```

### Setup (EN)

Prerequisites:

- Flutter SDK (version supporting Dart ^3.5.4, e.g., Flutter 3.24.x)
- A Firebase project (Auth, Firestore, Vertex AI access)

Steps:

1. Dependencies

```
flutter pub get
```

2. Firebase configuration

- Run `flutterfire configure` and select your platforms.
- Add `android/app/google-services.json` and `GoogleService-Info.plist` for iOS/macOS.
- Update `lib/firebase_options.dart` for your project.
- In Firebase Console enable:
  - Authentication → Email/Password
  - Firestore Database → Set rules appropriately for dev
  - Vertex AI / Generative AI access → Enabled for your project

3. Desktop (optional)

```
flutter config --enable-windows-desktop
```

4. Run

```
flutter run -d windows   # or -d chrome / -d android
```

---

### Önemli Notlar (TR)

- Windows’ta pencere boyutu `1700x900` olarak sabitlenir (`window_manager`).
- `UserModel` Firestore’da `users/{uid}` dokümanında saklanır ve AI prompt’u için minimal bir JSON’a dönüştürülür.
- Gemini yanıtları JSON blokları şeklinde beklenir; yanıtlar kod bloğu işaretlerinden temizlenerek parse edilir.

### Notes (EN)

- On Windows, the app enforces a fixed window size `1700x900` via `window_manager`.
- `UserModel` is stored in `users/{uid}` and converted to a minimal JSON for AI prompts.
- Gemini responses are expected as JSON; code-fence markers are stripped before parsing.

---

### Lisans / License

Telif bilgisi belirtilmemiştir. Gerekirse lisans ekleyin.

No license specified. Add one if needed.

### Ekran Görüntüleri / Screenshots

#### Kimlik Doğrulama / Authentication

![Login](assets/readme/login.JPG)

![Register](assets/readme/register.JPG)

#### Ana Sayfa / Main

![Main](assets/readme/main.JPG)

#### Soru Akışı / Question Flow

![Question 1](assets/readme/question1.JPG)

![Question 2](assets/readme/question2.JPG)

![Question 3](assets/readme/question3.JPG)

#### AI Çalışma Planı ve Sohbet / AI Study Plan & Chat

![AI 1](assets/readme/ai1.JPG)

![AI 2](assets/readme/ai2.JPG)

![AI 3](assets/readme/ai3.JPG)
