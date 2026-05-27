# Rancangan Diagram Data EduSel with Raccoo

Dokumen ini menjelaskan rancangan data aplikasi **EduSel with Raccoo** berdasarkan kode proyek internal **MoodMates** saat ini. Aplikasi memakai penyimpanan lokal `shared_preferences`, jadi diagram ini tidak menggambarkan database server, tetapi struktur data konseptual dan alur data yang disimpan di perangkat.

## Ringkasan Data

Data aplikasi terbagi menjadi dua jenis:

1. Data master
   - Daftar permainan.
   - Daftar emosi.
   - Kartu emosi, target ekspresi, dan skenario situasi sosial.
   - Aset gambar, audio, video, dan model TFLite.

2. Data transaksi/pengguna
   - Profil anak.
   - Progres permainan per anak.
   - PIN guru dalam bentuk hash.
   - Resume sementara permainan Raccoo Think.

## Entity Relationship Diagram

```mermaid
erDiagram
    CHILD_PROFILE ||--o{ GAME_PROGRESS_STAT : has
    GAME_CATALOG ||--o{ GAME_PROGRESS_STAT : tracked_by
    CHILD_PROFILE ||--o| SOCIAL_RESUME_STATE : may_have
    SOCIAL_RESUME_STATE }o--o{ THINK_SCENARIO : stores_selected_ids
    THINK_SCENARIO ||--|| THINK_CHOICE : has_choice_a
    THINK_SCENARIO ||--|| THINK_CHOICE : has_choice_b
    EMOTION ||--o{ FEEL_CARD : describes
    EMOTION ||--o{ MIRROR_TARGET : trains
    MEDIA_ASSET ||--o{ FEEL_CARD : used_by
    MEDIA_ASSET ||--o{ MIRROR_TARGET : used_by
    MEDIA_ASSET ||--o{ THINK_SCENARIO : used_by
    TEACHER_SECURITY ||--|| APP_SETTINGS : stored_in
    APP_SETTINGS ||--o{ CHILD_PROFILE : stores_profiles

    CHILD_PROFILE {
        string id PK
        string childName
    }

    GAME_CATALOG {
        string gameId PK
        string displayName
        string route
        string type
    }

    GAME_PROGRESS_STAT {
        string profileId FK
        string gameId FK
        int playCount
        int correctCount
        datetime lastPlayed
        float accuracy "computed"
        int stars "computed"
    }

    SOCIAL_RESUME_STATE {
        string profileId FK
        int currentLevel
        int questionInLevel
        int levelCorrect
        int totalCorrect
        json scenarioIds
    }

    THINK_SCENARIO {
        string id PK
        int level
        string theme
        string situationLabel
        string question
        string imagePath
    }

    THINK_CHOICE {
        string label
        string emoji
        bool isCorrect
        string feedback
        string imagePath
    }

    EMOTION {
        string name PK
        string labelId
        string characterAsset
        string audioAsset
    }

    FEEL_CARD {
        string emotion FK
        string description
        string raccooSpeech
        string whenExamples
        string videoPath
    }

    MIRROR_TARGET {
        string emotion FK
        bool mlKitDetectable
        string instruction
        string raccooTip
        string feedbackMatch
        string videoPath
    }

    MEDIA_ASSET {
        string path PK
        string type
        string feature
    }

    TEACHER_SECURITY {
        string pinHash
    }

    APP_SETTINGS {
        int schemaVersion
        string activeProfileId
    }
```

## Data Flow Diagram

```mermaid
flowchart TD
    UserChild[Anak] --> ProfileUI[Profile / Home Screen]
    Teacher[Guru] --> PinUI[PIN Screen]
    Teacher --> Dashboard[Dashboard Guru]

    ProfileUI --> ProgressProvider[ProgressProvider]
    Dashboard --> ProgressProvider
    PinUI --> StorageService[StorageService]

    ProgressProvider --> StorageService
    StorageService --> SharedPrefs[(Shared Preferences Lokal)]

    Home[Home Screen] --> FeelCards[Raccoo Feel Cards]
    Home --> Mirror[Raccoo Mirror]
    Home --> Think[Raccoo Think]

    FeelCards --> ProgressProvider
    Think --> ProgressProvider
    Think --> StorageService

    Mirror --> Camera[Camera]
    Mirror --> FaceDetector[ML Kit Face Detector]
    FaceDetector --> TFLite[FER TFLite Model]
    TFLite --> Mirror
    Mirror --> ProgressProvider

    AudioAssets[Audio Assets] --> FeelCards
    AudioAssets --> Mirror
    AudioAssets --> Think
    ImageAssets[Image Assets] --> FeelCards
    ImageAssets --> Mirror
    ImageAssets --> Think
    VideoAssets[Video Assets] --> FeelCards
    VideoAssets --> Mirror

    SharedPrefs --> ProgressScreen[Progress Screen]
    ProgressScreen --> Teacher
    Dashboard --> CSV[CSV Export View]
```

## Skema Penyimpanan Fisik

Penyimpanan aktual ada di `StorageService` dengan key berikut:

| Key `shared_preferences` | Tipe | Isi | Dipakai untuk |
| --- | --- | --- | --- |
| `moodmates_profiles` | JSON string | `List<GameProgress>` | Semua profil anak dan progresnya |
| `moodmates_active_profile_id` | string | ID profil aktif | Menentukan anak yang sedang bermain |
| `moodmates_pin_hash` | string | SHA-256 PIN guru | Validasi akses dashboard guru |
| `moodmates_schema_version` | int | Versi skema data | Migrasi data lokal |
| `moodmates_progress` | JSON string | Legacy single profile | Migrasi data lama ke `moodmates_profiles` |
| `social_situations_resume_<profileId>` | JSON string | Resume Raccoo Think per profil | Melanjutkan level yang belum selesai |

Contoh struktur `moodmates_profiles`:

```json
[
  {
    "id": "1712345678901",
    "childName": "Alya",
    "playCounts": {
      "emotion_recognition": 0,
      "expression_mirroring": 3,
      "social_situations": 6,
      "feel_cards": 1
    },
    "correctCounts": {
      "emotion_recognition": 0,
      "expression_mirroring": 2,
      "social_situations": 5,
      "feel_cards": 1
    },
    "lastPlayed": {
      "emotion_recognition": null,
      "expression_mirroring": "2026-05-06T10:30:00.000",
      "social_situations": "2026-05-06T10:45:00.000",
      "feel_cards": "2026-05-06T11:00:00.000"
    }
  }
]
```

Contoh struktur resume Raccoo Think:

```json
{
  "currentLevel": 2,
  "questionInLevel": 0,
  "levelCorrect": 0,
  "totalCorrect": 6,
  "scenarioIds": {
    "1": ["sharing_1", "empathy_2"],
    "2": ["emoregulation_1", "assertive_3"],
    "3": ["selfcontrol_4", "conflict_2"]
  }
}
```

## Cara Data Dipakai di Aplikasi

1. Saat aplikasi dibuka
   - `StorageService.init()` membuka `SharedPreferences`.
   - Jika ada data lama di `moodmates_progress`, data dimigrasi ke `moodmates_profiles`.
   - `ProgressProvider.load()` memuat semua profil dan menentukan profil aktif.

2. Saat profil anak dibuat
   - Pengguna mengisi nama anak.
   - `ProgressProvider.addProfile(name)` membuat `GameProgress.empty`.
   - Data disimpan ke `moodmates_profiles`.
   - `moodmates_active_profile_id` diisi dengan ID profil baru.

3. Saat anak menyelesaikan ronde/permainan
   - Screen permainan memanggil `recordSession(gameId, wasCorrect)`.
   - `playCounts[gameId]` bertambah 1.
   - Jika benar, `correctCounts[gameId]` bertambah 1.
   - `lastPlayed[gameId]` diisi waktu terbaru.
   - Data profil aktif disimpan ulang ke `moodmates_profiles`.

4. Saat guru membuka dashboard
   - Guru memasukkan PIN.
   - PIN dicocokkan dengan `moodmates_pin_hash`.
   - Dashboard membaca data aktif dari `ProgressProvider`.
   - Nilai akurasi, total sesi, total benar, dan bintang dihitung dari `GameProgress`.

5. Saat Raccoo Think ditinggalkan sebelum selesai
   - App menyimpan checkpoint per level ke `social_situations_resume_<profileId>`.
   - Saat permainan dibuka lagi, app menawarkan lanjut dari checkpoint.
   - Jika level terakhir selesai, resume dihapus.

## Game ID Yang Digunakan

| Game ID | Nama fitur | Status |
| --- | --- | --- |
| `feel_cards` | Raccoo Feel Cards | Dipakai di menu utama |
| `expression_mirroring` | Raccoo Mirror | Dipakai di menu utama |
| `social_situations` | Raccoo Think | Dipakai di menu utama |
| `emotion_recognition` | Emotion Recognition lama | Masih ada di model/screen, tetapi tidak muncul di menu utama saat ini |

## Cara Menggunakan Diagram Ini

1. Untuk skripsi
   - Pakai bagian "Entity Relationship Diagram" untuk menjelaskan struktur data.
   - Pakai bagian "Data Flow Diagram" untuk menjelaskan alur data dari UI, provider, service, sampai penyimpanan lokal.
   - Pakai tabel "Skema Penyimpanan Fisik" untuk menjelaskan implementasi data di aplikasi.

2. Untuk melihat diagram visual
   - Buka file ini di editor yang mendukung Mermaid, misalnya VS Code dengan Markdown Preview Mermaid.
   - Alternatif: salin isi blok Mermaid ke Mermaid Live Editor.
   - Jika dimasukkan ke laporan, export diagram Mermaid menjadi PNG/SVG.

3. Untuk pengembangan aplikasi
   - Jika menambah permainan baru, tambahkan `gameId` ke `GameProgress.allGameIds`.
   - Pastikan screen permainan memanggil `recordSession`.
   - Tambahkan nama permainan di progress/dashboard agar tidak tampil sebagai raw `gameId`.
   - Jika ada data sementara baru, gunakan key `shared_preferences` yang menyertakan `profileId` agar data tiap anak tidak tercampur.

## Catatan Privasi Data

- Kamera hanya dipakai untuk deteksi ekspresi di Raccoo Mirror.
- Frame kamera diproses sementara dan tidak disimpan sebagai data progres.
- PIN guru tidak disimpan dalam bentuk asli, hanya hash SHA-256.
- Semua data progres tersimpan lokal di perangkat, bukan dikirim ke server.

## Referensi Kode

| Bagian | File |
| --- | --- |
| Model progres | `lib/models/game_progress.dart` |
| Model emosi | `lib/models/emotion.dart` |
| Penyimpanan lokal | `lib/services/storage_service.dart` |
| State progres | `lib/providers/progress_provider.dart` |
| Raccoo Feel Cards | `lib/screens/feel_cards/feel_cards_screen.dart` |
| Raccoo Mirror | `lib/screens/expression_mirroring/expression_mirroring_screen.dart` |
| Deteksi ekspresi | `lib/screens/expression_mirroring/face_detector_service.dart` |
| Raccoo Think | `lib/screens/social_situations/social_situations_screen.dart` |
| Dashboard guru | `lib/screens/teacher_mode/teacher_dashboard_screen.dart` |
