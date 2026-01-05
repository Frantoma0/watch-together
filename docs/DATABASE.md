# База данни - Схема и Структура

## 📊 Entity-Relationship Диаграма

```mermaid
erDiagram
    USERS ||--o{ VIDEOS : "качва"
    USERS ||--o{ ROOMS : "създава"
    USERS ||--o{ ROOM_MEMBERS : "участва"
    VIDEOS ||--o{ SUBTITLES : "има"
    VIDEOS ||--o{ TRANSCODES : "има"
    VIDEOS ||--o{ ROOMS : "гледа се в"
    ROOMS ||--o{ ROOM_MEMBERS : "съдържа"
    ROOMS ||--o{ PLAYBACK_EVENTS : "генерира"

    USERS {
        uuid id PK
        string email UK
        string password_hash
        string role
        bigint storage_quota_bytes
        bigint storage_used_bytes
        timestamp inserted_at
        timestamp updated_at
    }

    VIDEOS {
        bigint id PK
        uuid uuid UK
        string title
        string storage_path
        string manifest_path
        string mime_type
        integer duration_seconds
        bigint size_bytes
        uuid uploaded_by_id FK
        string status
        string checksum
        jsonb metadata
        boolean is_public
        string storage_type
        string google_drive_url
        timestamp inserted_at
        timestamp updated_at
    }

    SUBTITLES {
        uuid id PK
        bigint video_id FK
        string language
        string label
        string storage_path
        bigint size_bytes
        timestamp inserted_at
        timestamp updated_at
    }

    TRANSCODES {
        uuid id PK
        bigint video_id FK
        string quality
        string codec
        string manifest_path
        string status
        bigint size_bytes
        timestamp inserted_at
        timestamp updated_at
    }

    ROOMS {
        uuid id PK
        bigint video_id FK
        uuid host_user_id FK
        boolean is_live
        string mode
        jsonb metadata
        timestamp inserted_at
        timestamp updated_at
    }

    ROOM_MEMBERS {
        bigint id PK
        uuid room_id FK
        uuid user_id FK
        string role
        timestamp joined_at
    }

    PLAYBACK_EVENTS {
        bigint id PK
        uuid room_id FK
        uuid user_id FK
        string event_type
        jsonb event_data
        timestamp inserted_at
    }
```

## 📋 Таблици и Полета

### 1. USERS (Потребители)

Съхранява информация за регистрираните потребители.

| Поле | Тип | Описание |
|------|-----|----------|
| `id` | UUID | Уникален идентификатор (PK) |
| `email` | STRING | Email адрес (unique) |
| `password_hash` | STRING | Bcrypt хеш на паролата |
| `role` | STRING | Роля: "user", "admin" |
| `storage_quota_bytes` | BIGINT | Квота за съхранение |
| `storage_used_bytes` | BIGINT | Използвано пространство |
| `inserted_at` | TIMESTAMPTZ | Дата на създаване |
| `updated_at` | TIMESTAMPTZ | Дата на последна промяна |

**Индекси:**
- Unique index на `email`

**Релации:**
- `has_many :videos` - Качени видеа
- `has_many :rooms` - Създадени стаи
- `has_many :room_members` - Членства в стаи

---

### 2. VIDEOS (Видеа)

Съхранява метаданни за качените видео файлове.

| Поле | Тип | Описание |
|------|-----|----------|
| `id` | BIGINT | Автоинкрементиращ ID (PK) |
| `uuid` | UUID | Уникален UUID (unique) |
| `title` | STRING(255) | Заглавие на видеото |
| `storage_path` | STRING(1024) | Път до оригиналния файл |
| `manifest_path` | STRING(1024) | Път до HLS manifest (.m3u8) |
| `mime_type` | STRING | MIME тип (video/mp4) |
| `duration_seconds` | INTEGER | Продължителност в секунди |
| `size_bytes` | BIGINT | Размер на файла в байтове |
| `uploaded_by_id` | UUID | FK към `users.id` |
| `status` | STRING | Статус: "uploaded", "transcoding", "ready", "failed" |
| `checksum` | STRING | MD5/SHA256 checksum |
| `metadata` | JSONB | Допълнителни метаданни |
| `is_public` | BOOLEAN | Публичен достъп |
| `storage_type` | STRING | "local" или "google_drive" |
| `google_drive_url` | STRING | Google Drive споделен линк |
| `inserted_at` | TIMESTAMPTZ | Дата на качване |
| `updated_at` | TIMESTAMPTZ | Дата на промяна |

**Индекси:**
- Index на `uploaded_by_id`
- Index на `status`
- Index на `inserted_at`
- Unique index на `uuid`

**Релации:**
- `belongs_to :uploader, User`
- `has_many :subtitles`
- `has_many :transcodes`
- `has_many :rooms`

---

### 3. SUBTITLES (Субтитри)

Съхранява субтитри за видеата.

| Поле | Тип | Описание |
|------|-----|----------|
| `id` | UUID | Уникален идентификатор (PK) |
| `video_id` | BIGINT | FK към `videos.id` |
| `language` | STRING(16) | Код на език (bg, en, ru) |
| `label` | STRING | Етикет ("Български", "English") |
| `storage_path` | STRING | Път до .vtt файла |
| `size_bytes` | BIGINT | Размер на файла |
| `inserted_at` | TIMESTAMPTZ | Дата на качване |
| `updated_at` | TIMESTAMPTZ | Дата на промяна |

**Индекси:**
- Index на `video_id`

**Релации:**
- `belongs_to :video`

**On Delete:** CASCADE - при изтриване на видео се изтриват субтитрите

---

### 4. TRANSCODES (Транскодирания)

Съхранява различни качества на транскодираните видеа (HLS).

| Поле | Тип | Описание |
|------|-----|----------|
| `id` | UUID | Уникален идентификатор (PK) |
| `video_id` | BIGINT | FK към `videos.id` |
| `quality` | STRING | Качество: "720p", "480p", "360p" |
| `codec` | STRING | Видео кодек (h264, h265) |
| `manifest_path` | STRING | Път до .m3u8 файла |
| `status` | STRING | Статус: "pending", "processing", "ready", "failed" |
| `size_bytes` | BIGINT | Размер на транскодираните файлове |
| `inserted_at` | TIMESTAMPTZ | Дата на създаване |
| `updated_at` | TIMESTAMPTZ | Дата на промяна |

**Индекси:**
- Index на `video_id`
- Index на `status`

**Релации:**
- `belongs_to :video`

**On Delete:** CASCADE

---

### 5. ROOMS (Стаи)

Виртуални стаи за синхронизирано гледане.

| Поле | Тип | Описание |
|------|-----|----------|
| `id` | UUID | Уникален идентификатор (PK) |
| `video_id` | BIGINT | FK към `videos.id` |
| `host_user_id` | UUID | FK към `users.id` (host на стаята) |
| `is_live` | BOOLEAN | Дали стаята е активна |
| `mode` | STRING | Режим: "host-driven", "democratic" |
| `metadata` | JSONB | Допълнителни настройки |
| `inserted_at` | TIMESTAMPTZ | Дата на създаване |
| `updated_at` | TIMESTAMPTZ | Дата на промяна |

**Индекси:**
- Index на `host_user_id`

**Релации:**
- `belongs_to :video`
- `belongs_to :host, User`
- `has_many :room_members`
- `has_many :playback_events`

**On Delete:** NILIFY - при изтриване на video/user се запазва стаята с NULL

---

### 6. ROOM_MEMBERS (Членове на стая)

Връзка между потребители и стаи.

| Поле | Тип | Описание |
|------|-----|----------|
| `id` | BIGINT | Автоинкрементиращ ID (PK) |
| `room_id` | UUID | FK към `rooms.id` |
| `user_id` | UUID | FK към `users.id` |
| `role` | STRING | Роля: "host", "participant" |
| `joined_at` | TIMESTAMPTZ | Кога се присъедини |

**Индекси:**
- Index на `room_id`
- Index на `user_id`

**Релации:**
- `belongs_to :room`
- `belongs_to :user`

**On Delete:** CASCADE - при изтриване на room/user се изтрива членството

---

### 7. PLAYBACK_EVENTS (Події на възпроизвеждане)

Логове на play/pause/seek събития.

| Поле | Тип | Описание |
|------|-----|----------|
| `id` | BIGINT | Автоинкрементиращ ID (PK) |
| `room_id` | UUID | FK към `rooms.id` |
| `user_id` | UUID | FK към `users.id` |
| `event_type` | STRING | Тип: "play", "pause", "seek" |
| `event_data` | JSONB | Данни: `{"time": 123.45}` |
| `inserted_at` | TIMESTAMPTZ | Кога се случи |

**Индекси:**
- GIN index на `event_data` (за JSONB заявки)
- Index на `room_id`
- Index на `inserted_at`

**Релации:**
- `belongs_to :room`
- `belongs_to :user`

---

### 8. OBAN_JOBS (Background Jobs)

Oban система за background задачи.

| Поле | Тип | Описание |
|------|-----|----------|
| `id` | BIGINT | PK |
| `state` | STRING | Статус: "available", "executing", "completed" |
| `queue` | STRING | Опашка: "default", "transcode" |
| `worker` | STRING | Worker клас |
| `args` | JSONB | Аргументи на задачата |
| `errors` | JSONB | Грешки при изпълнение |
| `attempt` | INTEGER | Брой опити |
| `max_attempts` | INTEGER | Максимални опити |
| `scheduled_at` | TIMESTAMPTZ | Планирано изпълнение |
| `attempted_at` | TIMESTAMPTZ | Опитано на |
| `completed_at` | TIMESTAMPTZ | Завършено на |

**Използва се за:**
- Транскодиране на видеа в background
- Cleanup на стари файлове
- Email нотификации

---

## 🔗 Релационна Схема

### Foreign Keys

```sql
-- VIDEOS
videos.uploaded_by_id -> users.id

-- SUBTITLES
subtitles.video_id -> videos.id (ON DELETE CASCADE)

-- TRANSCODES
transcodes.video_id -> videos.id (ON DELETE CASCADE)

-- ROOMS
rooms.video_id -> videos.id (ON DELETE SET NULL)
rooms.host_user_id -> users.id (ON DELETE SET NULL)

-- ROOM_MEMBERS
room_members.room_id -> rooms.id (ON DELETE CASCADE)
room_members.user_id -> users.id (ON DELETE CASCADE)

-- PLAYBACK_EVENTS
playback_events.room_id -> rooms.id
playback_events.user_id -> users.id
```

### Cascade Правила

| Таблица | Foreign Key | On Delete |
|---------|-------------|-----------|
| Videos | uploaded_by_id | SET NULL |
| Subtitles | video_id | CASCADE |
| Transcodes | video_id | CASCADE |
| Rooms | video_id | SET NULL |
| Rooms | host_user_id | SET NULL |
| Room Members | room_id | CASCADE |
| Room Members | user_id | CASCADE |

---

## 📊 Примерни Заявки

### Намиране на всички видеа на потребител

```sql
SELECT v.*
FROM videos v
WHERE v.uploaded_by_id = 'user-uuid-here'
ORDER BY v.inserted_at DESC;
```

### Намиране на всички членове в стая

```sql
SELECT u.email, rm.role, rm.joined_at
FROM room_members rm
JOIN users u ON u.id = rm.user_id
WHERE rm.room_id = 'room-uuid-here';
```

### Намиране на всички субтитри за видео

```sql
SELECT s.*
FROM subtitles s
WHERE s.video_id = 123
ORDER BY s.language;
```

### Статистика за транскодирания

```sql
SELECT
  status,
  COUNT(*) as count,
  SUM(size_bytes) as total_size
FROM transcodes
GROUP BY status;
```

---

## 🔒 Сигурност

### Защита на данни

- **Password Hashing**: Bcrypt с cost factor 12
- **UUID като Primary Keys**: По-сигурно от sequential IDs
- **JSONB Validation**: Validate преди insert
- **Foreign Key Constraints**: Гарантира referential integrity

### Индекси за производителност

- Всички FK полета са индексирани
- GIN index на JSONB полета за бързо търсене
- Composite indices за често използвани заявки

---

## 📈 Миграции

Всички промени в схемата се правят чрез Ecto migrations в `/priv/repo/migrations/`.

Пример:
```bash
mix ecto.gen.migration add_new_field_to_videos
mix ecto.migrate
```

За rollback:
```bash
mix ecto.rollback
```
