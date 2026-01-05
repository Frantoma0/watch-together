# WatchTogether 🎬

**WatchTogether** е модерна уеб платформа за синхронизирано гледане на видео съдържание в реално време с множество потребители.

## 📋 Съдържание

- [Обща информация](#обща-информация)
- [Основни функционалности](#основни-функционалности)
- [Технологичен стек](#технологичен-стек)
- [Инсталация и стартиране](#инсталация-и-стартиране)
- [Архитектура](#архитектура)
- [Документация](#документация)
- [API Reference](#api-reference)

## 🎯 Обща информация

WatchTogether позволява на потребители да:
- Качват видео файлове (MP4) или линкове от Google Drive
- Създават виртуални стаи за синхронизирано гледане
- Качват и синхронизират субтитри (WebVTT формат)
- Контролират възпроизвеждането в реално време
- Управляват участниците в стаята (kick функционалност за host)

## ✨ Основни функционалности

### 🎥 Видео управление
- **Качване на видео файлове** - Поддръжка на MP4 формат
- **Google Drive интеграция** - Директно стрийминг от Google Drive
- **HLS транскодиране** - Автоматично транскодиране за адаптивно качество
- **Субтитри** - Качване и синхронизация на WebVTT субтитри на български и други езици

### 👥 Многопотребителско гледане
- **Реално време синхронизация** - Phoenix Channels за WebSocket комуникация
- **Автоматична синхронизация** - Play, pause, seek събития се синхронизират между всички потребители
- **Стаи** - Виртуални стаи с уникални кодове за споделяне
- **Управление на участници** - Host може да премахва (kick) потребители

### 🎨 Потребителски интерфейс
- **Plyr video player** - Модерен, настройваем видео плейър
- **Responsive дизайн** - Оптимизиран за различни екрани
- **Тъмна тема** - Приятен за очите дизайн
- **Субтитри с настройки** - Избор на език, размер, стил

### 🔐 Аутентикация и сигурност
- **JWT базирана аутентикация** - Сигурни токени
- **Защитени маршрути** - Контрол на достъпа
- **CORS поддръжка** - Cloudflare Tunnel интеграция

## 🛠 Технологичен стек

### Backend
- **Elixir 1.14+** - Функционален, конкурентен език
- **Phoenix Framework 1.7** - Модерен уеб framework
- **Phoenix Channels** - WebSocket комуникация в реално време
- **PostgreSQL** - Релационна база данни
- **Ecto** - Database wrapper и query builder
- **Oban** - Background job processing (за транскодиране)
- **FFmpeg** - Видео обработка и HLS транскодиране

### Frontend
- **Vanilla JavaScript (ES6+)** - Без framework dependencies
- **Vite** - Бърз build tool и dev server
- **Plyr.js** - Видео плейър
- **HLS.js** - HLS стрийминг поддръжка
- **Phoenix Socket** - WebSocket клиент

### DevOps
- **Docker** - Контейнеризация (опционално)
- **Cloudflare Tunnel** - Публичен достъп до localhost
- **Mix** - Build tool и dependency manager

## 🚀 Инсталация и стартиране

### Предварителни изисквания

- Elixir 1.14 или по-нова версия
- Erlang/OTP 25 или по-нова версия
- PostgreSQL 14+
- Node.js 18+ и npm
- FFmpeg (за видео транскодиране)

### Стъпки за инсталация

#### 1. Клониране на репозитория

```bash
git clone https://github.com/your-username/watch-together.git
cd watch-together
```

#### 2. Backend настройка

```bash
# Инсталиране на dependencies
mix deps.get

# Създаване на базата данни
mix ecto.create

# Прилагане на миграции
mix ecto.migrate

# (Опционално) Seed данни
mix run priv/repo/seeds.exs
```

#### 3. Frontend настройка

```bash
cd frontend
npm install
cd ..
```

#### 4. Конфигурация

Създайте файл `config/dev.secret.exs` (ако не съществува):

```elixir
import Config

config :watch_together, WatchTogether.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "watch_together_dev",
  port: 5432

config :watch_together, WatchTogetherWeb.Endpoint,
  secret_key_base: "your-secret-key-here"
```

#### 5. Стартиране на сървъра

```bash
# Стартира backend (Phoenix) на порт 4000 и frontend (Vite) на порт 5173
mix phx.server
```

Отворете браузър на:
- Frontend: http://localhost:5173
- Backend API: http://localhost:4000

### Използване с Cloudflare Tunnel

```bash
# В отделен терминал
cloudflare tunnel --url http://localhost:5173
```

## 📐 Архитектура

Вижте пълната [архитектурна документация](./docs/ARCHITECTURE.md) за подробности.

### High-Level Overview

```
┌─────────────────┐         ┌──────────────────┐         ┌─────────────────┐
│   Frontend      │         │   Phoenix        │         │   PostgreSQL    │
│   (Vite/JS)     │ ←────→  │   Backend        │ ←────→  │   Database      │
│                 │         │                  │         │                 │
│  - Plyr Player  │         │  - REST API      │         │  - Videos       │
│  - WebSocket    │         │  - Channels      │         │  - Users        │
│  - UI Logic     │         │  - Auth          │         │  - Rooms        │
└─────────────────┘         └──────────────────┘         └─────────────────┘
                                     │
                                     │
                            ┌────────▼────────┐
                            │   Oban Jobs     │
                            │  - Transcode    │
                            │  - Cleanup      │
                            └─────────────────┘
```

## 📚 Документация

Пълна документация се намира в папката `/docs`:

- [Архитектура](./docs/ARCHITECTURE.md) - Системна архитектура и компоненти
- [База данни](./docs/DATABASE.md) - Схема, таблици, релации
- [API](./docs/API.md) - REST API endpoints
- [WebSocket Events](./docs/WEBSOCKET.md) - Realtime события
- [UML Диаграми](./docs/UML.md) - Class, Sequence, Use Case диаграми
- [Data Flow](./docs/DATAFLOW.md) - Диаграми на потока от данни
- [Deployment](./docs/DEPLOYMENT.md) - Production deployment guide

## 🔌 API Reference

### Аутентикация

```http
POST /api/auth/register
POST /api/auth/login
POST /api/auth/logout
GET  /api/auth/me
```

### Видеа

```http
GET    /api/videos
GET    /api/videos/:id
POST   /api/videos
DELETE /api/videos/:id
```

### Стаи

```http
GET    /api/rooms/:id
POST   /api/rooms
```

### Субтитри

```http
GET    /api/videos/:video_id/subtitles
POST   /api/videos/:video_id/subtitles
DELETE /api/subtitles/:id
```

За пълна API документация, вижте [docs/API.md](./docs/API.md).

## 🤝 Contributing

Ако желаете да допринесете към проекта:

1. Fork репозиторито
2. Създайте feature branch (`git checkout -b feature/amazing-feature`)
3. Commit промените (`git commit -m 'Add amazing feature'`)
4. Push към branch (`git push origin feature/amazing-feature`)
5. Отворете Pull Request

## 📝 Лиценз

Този проект е лицензиран под MIT License.

## 👨‍💻 Автор

Вашето име / Вашият екип

## 🙏 Благодарности

- Phoenix Framework
- Plyr.js
- HLS.js
- PostgreSQL
- Elixir Community
