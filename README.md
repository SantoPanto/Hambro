# Hambro — Kişisel Çevrimdışı Antrenman ve Spor Takip Uygulaması

**Hambro**, spor salonunda veya antrenman sırasında set, tekrar, ağırlık ve RPE/RIR verilerini sürtünmesiz biçimde kaydetmek için geliştirilmiş, **tamamen çevrimdışı (sunucusuz)** çalışan çok platformlu bir Flutter uygulamasıdır.

Masaüstü (Windows / macOS) ve mobil (Android / iOS) cihazlara uyumlu (responsive) arayüz sunar. Veritabanı cihazın yerel hafızasında **Isar** ile saklanır; harici sunucu veya internet bağlantısı gerektirmez.

---

## Kısa Kullanım Açıklaması

Uygulama 6 ana sekmeden oluşur:

1. **Genel Bakış (Dashboard):** Toplam kaldırılan hacim (`Ağırlık × Tekrar × Set`), toplam antrenman, tamamlanan set ve aktif gün özetlerini gösterir. GitHub tarzı **Hacim Isı Haritası (Heatmap)** üzerinden herhangi bir güne tıklayarak o günkü toplam tonajı inceleyebilir veya tek tuşla hızlı antrenman başlatabilirsiniz.
2. **Antrenman (Aktif Oturum & Geçmiş Girişi):**
   - **Canlı Oturum:** Boş oturum veya kayıtlı bir şablonla başlayabilir, egzersiz ekleyip her set için `kg` / `lbs` cinsinden ağırlık, tekrar ve `RPE/RIR (1–10)` girebilirsiniz.
   - **Önceki Set Hafızası:** Bir egzersiz eklendiğinde, o egzersizin bir önceki antrenmandaki ağırlık ve tekrar verileri etkin birime dönüştürülerek silik metin (placeholder) olarak gösterilir.
   - **Dinlenme Zamanlayıcısı:** Set tamamlandı işaretine basıldığında duvar saati tabanlı geri sayım otomatik başlar ve oturum kesintiye uğrasa bile (kapatıp açma / arka plana alma) aktif oturum taslağıyla birlikte geri yüklenir.
   - **Geçmiş Tarihli Antrenman Girişi:** Önceden tamamlanmış bir antrenmanı kronometre ve dinlenme sayacı olmadan geçmiş bir tarihe kaydedebilirsiniz; önceki set önerileri yalnızca seçilen tarihten önceki kayıtlardan hesaplanır.
3. **Şablonlar (Routines):** Tekrarlanan programlar (*Push*, *Pull*, *Ağır Bacak Günü* vb.) oluşturabilir, hareket sırasını değiştirebilir, hareket bazında `kg`/`lbs` birimi, hedef set/tekrar/RPE ve şablona özel dinlenme süresi (en fazla 10 dakika) tanımlayabilirsiniz. Şablonla yapılan antrenmanda değer değiştirildiğinde bitişte şablonu güncelleme seçeneği sunulur.
4. **Analiz (Analytics):**
   - **1RM Tahmini:** Arama destekli egzersiz seçici ile **Epley** ve **Brzycki** formüllerine göre tek tekrar maksimumu (1RM) gelişim grafiği.
   - **Kas Grubu Hacim Dağılımı:** Haftalık (7G), Aylık (28G) ve Yıllık periyotlarda kas grubu başına toplam tonaj grafiği.
   - **Vücut Ağırlığı ve Hacim Korelasyonu:** Günlük vücut ağırlığı kaydı ve antrenman hacmiyle üst üste karşılaştırma grafiği.
   - Tüm grafikler tarih/dönem, değer ve birim içeren erişilebilir metin özetleriyle desteklenir.
5. **Egzersizler:** Genişletilmiş varsayılan egzersiz havuzunda metin araması, kategori, kas grubu ve ekipman filtreleriyle gezinebilir; her hareketin detay sayfasından hedef kasları ve uygulama rehberini okuyabilir veya kendi özel egzersizinizi ekleyebilirsiniz.
6. **FAQ (Sıkça Sorulan Sorular):** Toplam hacim, set/tekrar, RPE/RIR, Epley ve Brzycki 1RM formülleri ile uygulama kullanımına dair kısa rehber içerir.

---

## Gereksinim Listesi

### Geliştirme Ortamı
- **Flutter SDK:** `3.24+` (test edilen sürüm: `Flutter 3.44.6`)
- **Dart SDK:** `^3.12.2`
- **Windows derlemesi için:** Visual Studio 2022 (*Desktop development with C++* iş yükü)
- **Android derlemesi için:** Android SDK (`compileSdk 36`), JDK `17+` ve Gradle
- **macOS / iOS derlemesi için:** macOS ortamında güncel Xcode ve CocoaPods

### Temel Paket Bağımlılıkları (`pubspec.yaml`)
| Paket | Sürüm | Kullanım Amacı |
| --- | --- | --- |
| `flutter_riverpod` | `^2.6.1` | Durum yönetimi (State Management) |
| `isar` & `isar_flutter_libs` | `^3.1.0+1` | Çevrimdışı yerel NoSQL veritabanı (Mobil & Masaüstü) |
| `path_provider` | `^2.1.5` | Platforma uygun yerel veri dizini erişimi |
| `fl_chart` | `^0.70.2` | 1RM, kas grubu tonajı ve korelasyon grafikleri |
| `flutter_heatmap_calendar` | `^1.0.5` | Takvim/ısı haritası desteği |
| `intl` | `^0.20.2` | Tarih ve sayı biçimlendirme |
| `uuid` | `^4.5.1` | Benzersiz kimlik üretimi |
| `flutter_lints` | `^6.0.0` | Statik kod analizi kuralları (`dev_dependencies`) |

---

## Kurulum Bilgileri

### 1. Bağımlılıkları Yükleme
Proje dizininde aşağıdaki komutu çalıştırın:

```bash
flutter pub get
```

### 2. Uygulamayı Çalıştırma
```bash
# Windows Masaüstü
flutter run -d windows

# Android (bağlı cihaz veya emülatör)
flutter run -d android

# macOS Masaüstü
flutter run -d macos
```

### 3. Sürüm (Release) Derlemesi Alma
```bash
# Windows Release
flutter build windows --release

# Android Release APK
flutter build apk --release
```

> **Android Gradle Notu:** `android/build.gradle.kts` içinde kilitli `isar_flutter_libs 3.1.0+1` eklentisi için `namespace` (`dev.isar.isar_flutter_libs`) ve `compileSdk = 36` uyumluluk ayarı tanımlıdır; temiz Android derlemeleri ek müdahale olmadan çalışır.

### 4. Statik Analiz ve Testler
```bash
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
```

Windows üzerinde gerçek yerel Isar veritabanı kurtarma ve başlangıç testlerini de dahil etmek için (PowerShell):

```powershell
$env:HAMBRO_TEST_ISAR_DLL = (Resolve-Path 'build/windows/x64/runner/Debug/isar.dll').Path
flutter test --no-pub --reporter expanded
```

---

## Kaynak Kod Yapısı

Proje, özellik tabanlı (**feature-first**) katmanlı mimari kullanır:

```text
lib/
├── main.dart                                  # Uygulama giriş noktası ve veritabanı açılış/kurtarma ekranı
├── app.dart                                   # Ana uygulama kabuğu, sekme yönetimi ve taslak geri yükleme
├── core/
│   ├── constants/
│   │   ├── app_colors.dart                    # Koyu tema ve WCAG AA kontrastlı renk paleti
│   │   ├── app_sizes.dart                     # Boşluk, yarıçap ve responsive kırılım sabitleri
│   │   └── default_exercises.dart             # Varsayılan egzersiz kütüphanesi
│   ├── database/
│   │   └── isar_service.dart                  # Isar başlatma, güvenli hata raporlama ve ilk kurulum tohumlama
│   ├── theme/
│   │   └── app_theme.dart                     # Material 3 tema yapılandırması
│   ├── utils/
│   │   ├── date_extensions.dart               # Tarih yardımcı uzantıları
│   │   └── formulas.dart                      # Hacim, Epley/Brzycki 1RM ve kg/lbs dönüşüm formülleri
│   └── widgets/
│       ├── custom_text_field.dart             # Erişilebilir sayısal set giriş alanı
│       └── responsive_layout.dart             # Mobil NavigationBar / Masaüstü kaydırılabilir NavigationRail
└── features/
    ├── dashboard/                             # Ana ekran metrik kartları ve hacim ısı haritası
    ├── workout_session/                       # Aktif oturum, önceki set hafızası, taslak depolama, dinlenme sayacı
    ├── routines/                              # Şablon CRUD ve Progressive Overload öneri motoru
    ├── analytics/                             # 1RM çizgi grafiği, kas grubu tonajı ve vücut ağırlığı korelasyonu
    ├── exercises/                             # Egzersiz kütüphanesi, arama/filtreleme, detay rehberi ve özel egzersiz
    └── faq/                                   # Terimler, formüller ve kullanım rehberi

test/
├── database_startup_test.dart                 # Veritabanı açılış kurtarma, dosya koruma ve şablon tohumlama testleri
├── workout_logic_test.dart                    # Birim dönüşümü, set doğrulama, taslak, performans, tarih ve sayaç testleri
├── responsive_a11y_test.dart                  # 5 ekran boyutu × 1x/2x metin, 48×48 dokunma hedefleri ve kontrast testleri
└── widget_test.dart                           # Uçtan uca egzersiz, şablon ve antrenman oturumu widget testleri
```

### Yerel Veri Dosyaları
Uygulama verileri platformun `ApplicationDocumentsDirectory` dizininde saklanır:
- `hambro_db.isar`: Egzersizler, antrenman oturumları, vücut ağırlığı ölçümleri ve şablonlar.
- `active_workout_draft.json` & `rest_timer_draft.json`: Kesinti sonrası otomatik geri yüklenen aktif antrenman ve dinlenme sayacı taslakları.
- `hambro_meta.json`: İlk kurulum metadata bayrağı (tüm şablonlar silindiğinde varsayılanların yeniden oluşturulmasını önler).
