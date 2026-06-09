# Setup Google Sign-In untuk Web

## ⚠️ Jika Google Sign-In Error pada Web

Error yang mungkin muncul:
```
"ClientID not set. Either set it on a <meta name="google-signin-client_id" content="CLIENT_ID" /> tag"
```

## ✅ Solusi

### Opsi 1: Test Tanpa Google Sign-In (Recommended untuk Development)
Gunakan Email/Password login untuk testing di web.

### Opsi 2: Setup Google OAuth untuk Web

#### Step 1: Setup Google Cloud Project
1. Buka [Google Cloud Console](https://console.cloud.google.com/)
2. Buat project baru atau gunakan project yang sudah ada
3. Enable Google+ API
4. Buat OAuth 2.0 credentials (Web application)
5. Tambahkan authorized redirect URIs:
   - `http://localhost:5000` (local dev)
   - `https://yourdomain.com` (production)

#### Step 2: Get Client ID
Dari Google Cloud Console, copy Client ID (format: `xxx.apps.googleusercontent.com`)

#### Step 3: Update web/index.html
```html
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="google-signin-client_id" content="YOUR_CLIENT_ID.apps.googleusercontent.com">
  <title>Gamifikasi Coding</title>
  <!-- ... rest of your HTML ... -->
</head>
<body>
  <!-- ... -->
</body>
</html>
```

#### Step 4: Run Web
```bash
flutter run -d chrome
```

## 📝 File Locations

**Web index.html:**
```
gamifikasi_app/
└── web/
    └── index.html
```

**Firebase config for Web:**
```
gamifikasi_app/
└── lib/
    └── config/
        └── firebase_options.dart  ← Add web credentials
```

## 🔐 Current Setup

Aplikasi sudah dikonfigurasi untuk:
- ✅ Email/Password login (works everywhere)
- ✅ Google Sign-In (Android/iOS - need credentials)
- ✅ Google Sign-In (Web - optional, needs setup above)

## 💡 For Local Testing

Di `lib/services/auth_service.dart`, Google Sign-In errors akan ditangani gracefully:
- Web platform akan fallback ke Email/Password
- Mobile akan tetap support Google Sign-In

## 🚀 Production Deployment

Pastikan untuk:
1. Update Firebase credentials untuk web platform
2. Add proper OAuth consent screen
3. Test Google Sign-In on all platforms
4. Use production client IDs

---

Untuk development, gunakan Email/Password login tanpa perlu setup Google OAuth! 🎉
