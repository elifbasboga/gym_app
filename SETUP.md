# IKC Fitness - Gym App Setup Guide

Flutter + Supabase ile geliştirilmiş spor salonu yönetim uygulaması.

## 🚀 Kurulum Adımları

### 1️⃣ Projeyi Clone'la
```bash
git clone https://github.com/<kullanıcı-adın>/gym_app.git
cd gym_app
```

### 2️⃣ Flutter Bağımlılıklarını Yükle
```bash
flutter pub get
```

### 3️⃣ Supabase Projeni Hazırla
- [Supabase Dashboard](https://supabase.com/dashboard) → Yeni proje oluştur
- **Settings → API** kısmından:
  - `Project URL` (örn: `https://xyz.supabase.co`)
  - `anon public` key'i kopyala

### 4️⃣ Veritabanı Tablolarını Oluştur
Supabase **SQL Editor**'da şu dosyaları sırayla çalıştır:
1. `db/sample_members_inserts.sql` → Tablo şemaları ve örnek veriler

### 5️⃣ Uygulamayı Çalıştır

**macOS:**
```bash
flutter run -d macos \
  --dart-define=S_SUPABASE_URL="<PROJECT_URL>" \
  --dart-define=S_SUPABASE_ANON_KEY="<ANON_KEY>"
```

**Chrome (Web):**
```bash
flutter run -d chrome \
  --dart-define=S_SUPABASE_URL="<PROJECT_URL>" \
  --dart-define=S_SUPABASE_ANON_KEY="<ANON_KEY>"
```

**Android/iOS:**
Aynı `--dart-define` parametrelerini ekle; device/emulator'ü başlat, `flutter run` ile çalıştır.

---

## 👤 Admin Kullanıcısı Oluşturma

```bash
cd tools
SUPABASE_URL="<PROJECT_URL>" \
SUPABASE_SERVICE_ROLE_KEY="<SERVICE_ROLE_KEY>" \
python3 create_admin.py \
  --email "admin@ikcu.com" \
  --password "Parola123!"
```

**⚠️ SERVICE_ROLE_KEY'i asla public repo'ya ekleme!**

---

## 🗂 Proje Yapısı
```
gym_app/
├── lib/
│   ├── main.dart              # Uygulama entry point
│   ├── pages/                 # Sayfalar (login, admin, home)
│   ├── services/              # Supabase servisleri
│   └── widgets/               # Custom UI bileşenleri
├── db/                        # SQL şemaları ve migration'lar
├── tools/                     # Python admin scriptleri
└── assets/                    # Resimler, logo
```

---

## 🔐 Güvenlik Notları
- `anon` key public olabilir (client-side), **service_role asla!**
- RLS (Row Level Security) tabloları korumalı; kendi politikalarını ekle
- Production'da `.env` dosyası kullan ve `.gitignore`'a ekle

---

## 🤝 Katkıda Bulunma
1. Bu repo'yu fork'la
2. Feature branch oluştur: `git checkout -b feature/yeni-ozellik`
3. Değişiklikleri commit et: `git commit -m 'Yeni özellik ekle'`
4. Branch'i push'la: `git push origin feature/yeni-ozellik`
5. Pull Request aç

---

## 📧 İletişim
Sorularınız için: [GitHub Issues](https://github.com/<kullanıcı-adın>/gym_app/issues)
