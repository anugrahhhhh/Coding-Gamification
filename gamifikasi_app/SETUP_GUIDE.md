# Panduan Setup Aplikasi Gamifikasi Coding

## 📋 Daftar Isi
1. [Prasyarat](#prasyarat)
2. [Struktur Direktori](#struktur-direktori)
3. [Konfigurasi Firebase](#konfigurasi-firebase)
4. [Instalasi Dependencies](#instalasi-dependencies)
5. [Menjalankan Aplikasi](#menjalankan-aplikasi)
6. [Fitur Utama](#fitur-utama)
7. [Database Schema](#database-schema)

## 🔧 Prasyarat
- Flutter SDK (v3.9.2 atau lebih baru)
- Dart SDK
- Firebase Project
- Android Studio atau Xcode
- Firebase CLI (opsional untuk konfigurasi lanjutan)

## 📁 Struktur Direktori

```
lib/
├── config/
│   ├── constants.dart           # Konstanta aplikasi
│   ├── firebase_config.dart     # Konfigurasi Firebase
│   └── firebase_options.dart    # Opsi Firebase per platform
├── models/
│   ├── user_model.dart          # Model data pengguna
│   ├── challenge_model.dart     # Model tantangan
│   ├── submission_model.dart    # Model submisi jawaban
│   ├── group_model.dart         # Model kelompok
│   ├── competition_model.dart   # Model kompetisi
│   ├── score_model.dart         # Model poin
│   └── leaderboard_model.dart   # Model leaderboard
├── services/
│   ├── firebase_service.dart    # Layanan Firebase umum
│   ├── auth_service.dart        # Layanan autentikasi
│   ├── challenge_service.dart   # Layanan tantangan
│   ├── submission_service.dart  # Layanan submisi
│   ├── group_service.dart       # Layanan kelompok
│   ├── competition_service.dart # Layanan kompetisi
│   ├── ai_analysis_service.dart # Layanan analisis AI
│   └── leaderboard_service.dart # Layanan leaderboard
├── providers/
│   ├── auth_provider.dart       # Provider autentikasi
│   ├── challenge_provider.dart  # Provider tantangan
│   ├── submission_provider.dart # Provider submisi
│   ├── group_provider.dart      # Provider kelompok
│   ├── competition_provider.dart# Provider kompetisi
│   ├── leaderboard_provider.dart# Provider leaderboard
│   └── user_provider.dart       # Provider pengguna
├── screens/
│   ├── auth/                    # Layar autentikasi
│   ├── home/                    # Layar beranda
│   ├── challenge/               # Layar tantangan
│   ├── group/                   # Layar kelompok
│   ├── competition/             # Layar kompetisi
│   ├── leaderboard/             # Layar leaderboard
│   └── admin/                   # Layar admin
├── widgets/
│   ├── custom_button.dart       # Tombol custom
│   ├── custom_app_bar.dart      # App bar custom
│   ├── loading_widget.dart      # Widget loading
│   ├── error_widget.dart        # Widget error
│   ├── challenge_card.dart      # Card tantangan
│   ├── leaderboard_card.dart    # Card leaderboard
│   └── group_card.dart          # Card kelompok
├── utils/
│   ├── colors.dart              # Palet warna
│   ├── text_styles.dart         # Gaya teks
│   ├── validators.dart          # Validator input
│   └── app_utils.dart           # Utility aplikasi
└── main.dart                     # Entry point aplikasi
```

## 🔐 Konfigurasi Firebase

### Langkah 1: Buat Firebase Project

1. Buka [Firebase Console](https://console.firebase.google.com/)
2. Klik "Create a new project"
3. Masukkan nama project: `gamifikasi-app`
4. Pilih lokasi dan buat project

### Langkah 2: Daftarkan Aplikasi

#### Untuk Android:
1. Di Firebase Console, klik "Add App" → Android
2. Masukkan package name: `com.example.gamifikasi_app`
3. Download `google-services.json`
4. Tempatkan file di: `android/app/`

#### Untuk iOS:
1. Di Firebase Console, klik "Add App" → iOS
2. Masukkan Bundle ID: `com.example.gamifikasiApp`
3. Download `GoogleService-Info.plist`
4. Tempatkan file di: `ios/Runner/`

### Langkah 3: Update Firebase Options

Edit file `lib/config/firebase_options.dart` dan ganti placeholder dengan credentials dari Firebase Console:

```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_ANDROID_API_KEY',
  appId: 'YOUR_ANDROID_APP_ID',
  messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
  projectId: 'gamifikasi-app',
  databaseURL: 'https://gamifikasi-app.firebaseio.com',
  storageBucket: 'gamifikasi-app.appspot.com',
);
```

### Langkah 4: Setup Firebase Firestore

1. Di Firebase Console, buka Firestore Database
2. Klik "Create Database"
3. Pilih "Start in production mode"
4. Pilih lokasi terdekat
5. Klik "Create"

### Langkah 5: Setup Firestore Security Rules

Di Firestore, buka tab "Rules" dan ganti dengan:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## 📦 Instalasi Dependencies

```bash
cd c:/Users/anugr/coding_gamificationn_app/gamifikasi_app

# Bersihkan build sebelumnya
flutter clean

# Dapatkan dependencies
flutter pub get

# (Untuk iOS) Dapatkan pods
cd ios
pod install
cd ..
```

## ▶️ Menjalankan Aplikasi

```bash
# Emulator Android
flutter run

# Device fisik
flutter run -d <device-id>

# Dengan mode release
flutter run --release

# Web (jika sudah dikonfigurasi)
flutter run -d chrome
```

## ✨ Fitur Utama

### 1. **Autentikasi**
- Login dengan Email/Password
- Login dengan Google
- Registrasi pengguna baru
- Reset password
- Tiga role: Student, Teacher, Admin

### 2. **Tantangan (Challenges)**
- Membuat tantangan (Teacher/Admin)
- Filter tantangan per kesulitan
- Filter per bahasa pemrograman
- Melihat statistik tantangan

### 3. **Sistem Poin AI**
- Analisis otomatis jawaban menggunakan AI
- Scoring 0-100% dengan algoritma:
  - Exact Match (25%)
  - Keyword Match (25%)
  - String Similarity (25%)
  - Structural Match (25%)
- Poin berdasarkan akurasi

### 4. **Manajemen Kelompok**
- Buat kelompok (3, 4, atau 5 orang)
- Undang anggota
- Kelola anggota
- Leaderboard kelompok
- Submisi kelompok

### 5. **Kompetisi**
- Sistem FIFO dengan kuota
- Pendaftaran individual/kelompok
- Status: Upcoming, Ongoing, Completed
- Leaderboard real-time

### 6. **Leaderboard**
- Individual leaderboard
- Group leaderboard
- Real-time updates
- Ranking badges (🥇 🥈 🥉)

## 📊 Database Schema

### Collections di Firestore:

#### users
```dart
{
  uid: String,
  email: String,
  fullName: String,
  role: String,           // 'student', 'teacher', 'admin'
  photoUrl: String,
  totalPoints: int,
  rank: int,
  createdAt: Timestamp,
  lastLogin: Timestamp,
  isActive: bool,
  groupIds: Array<String>,
  competitionIds: Array<String>,
}
```

#### challenges
```dart
{
  id: String,
  title: String,
  description: String,
  content: String,        // Problem statement
  expectedAnswer: String,
  difficulty: String,     // 'easy', 'medium', 'hard', 'expert'
  pointsValue: int,
  createdBy: String,      // UID
  createdAt: Timestamp,
  updatedAt: Timestamp,
  totalSubmissions: int,
  successfulSubmissions: int,
  tags: Array<String>,
  language: String,       // 'dart', 'python', 'javascript'
  isActive: bool,
}
```

#### submissions
```dart
{
  id: String,
  userId: String,
  challengeId: String,
  answer: String,
  aiScore: double,        // 0.0 - 1.0
  pointsEarned: int,
  status: String,         // 'pending', 'completed'
  submittedAt: Timestamp,
  feedback: String,
  groupId: String,        // Optional
  isGroupSubmission: bool,
}
```

#### groups
```dart
{
  id: String,
  name: String,
  description: String,
  leaderId: String,
  memberIds: Array<String>,
  maxMembers: int,        // 3, 4, 5
  createdAt: Timestamp,
  updatedAt: Timestamp,
  totalPoints: int,
  rank: int,
  isActive: bool,
}
```

#### competitions
```dart
{
  id: String,
  title: String,
  description: String,
  quota: int,             // Maximum participants
  registeredCount: int,   // Current registrants
  startDate: Timestamp,
  endDate: Timestamp,
  status: String,         // 'upcoming', 'ongoing', 'completed'
  createdBy: String,
  createdAt: Timestamp,
  registeredUsers: Array<String>,
  registeredGroups: Array<String>,
  competitionType: String,// 'individual' or 'group'
  maxTeamSize: int,
}
```

#### leaderboards
```dart
{
  id: String,             // userId or 'group_' + groupId
  entityId: String,
  entityType: String,     // 'user' or 'group'
  entityName: String,
  rank: int,
  totalPoints: int,
  challengesCompleted: int,
  averageAccuracy: double,
  lastUpdated: Timestamp,
  photoUrl: String,
}
```

#### scores
```dart
{
  id: String,
  userId: String,
  groupId: String,        // Optional
  challengeId: String,
  pointsEarned: int,
  accuracy: double,
  earnedAt: Timestamp,
  submissionId: String,
}
```

## 🚀 Development Tips

### Menambah Fitur Baru
1. Create model di `lib/models/`
2. Create service di `lib/services/`
3. Create provider di `lib/providers/`
4. Create screen di `lib/screens/`
5. Update routing di `main.dart`

### Testing
```bash
flutter test
```

### Build APK
```bash
flutter build apk --release
```

### Build Web
```bash
flutter build web --release
```

## 🔍 Troubleshooting

### Firebase Connection Error
- Pastikan internet stabil
- Verify Firebase credentials
- Check Firestore security rules

### Build Error
```bash
flutter clean
flutter pub get
flutter pub upgrade
```

### APK Size Besar
```bash
flutter build apk --split-per-abi --release
```

## 📚 Referensi
- [Flutter Documentation](https://flutter.dev/docs)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Provider Package](https://pub.dev/packages/provider)
- [Cloud Firestore](https://firebase.google.com/docs/firestore)

## 📞 Support
Untuk bantuan lebih lanjut, silakan buka issue di repository atau hubungi tim development.
