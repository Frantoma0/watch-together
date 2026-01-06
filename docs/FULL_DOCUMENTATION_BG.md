# РЕЗЮМЕ НА ПРОЕКТА

## Обща информация

**WatchTogether** е модерна уеб платформа за синхронизирано гледане на видео съдържание в реално време с множество потребители. Системата позволява на потребители да качват видео файлове, да създават виртуални стаи и да гледат съдържание заедно с автоматична синхронизация на възпроизвеждането.

## Ключови характеристики

- **Реално време синхронизация** - WebSocket базирана комуникация
- **Многопотребителско гледане** - Неограничен брой участници в стая
- **Google Drive интеграция** - Директно стрийминг от облак
- **HLS транскодиране** - Адаптивно качество на видеото
- **Субтитри** - Поддръжка на множество езици
- **Управление на участници** - Host може да премахва потребители

## Технологичен стек

- **Backend**: Elixir, Phoenix Framework, PostgreSQL
- **Frontend**: Vanilla JavaScript, Vite, Plyr.js
- **Real-time**: Phoenix Channels (WebSocket)
- **Video**: FFmpeg, HLS.js

\newpage

# 1. ПРОБЛЕМ И РЕШЕНИЕ

## 1.1 Какъв проблем решава WatchTogether?

### 1.1.1 Социалната изолация в дигиталната епоха

В съвременния свят, географската разпръснатост на приятели и семейства е норма, а не изключение. Хората живеят в различни градове, страни и континенти, но желанието да споделят преживявания остава фундаментална човешка потребност. Гледането на филми и сериали е традиционно социална активност, но технологията досега не е предоставила задоволително решение за виртуално споделяне на това преживяване.

**Статистика:**
- Над **60% от младите хора** (18-35 години) живеят далеч от родния си град
- **COVID-19 пандемията** постави в изолация милиарди хора по целия свят
- **Дистанционната работа** създаде нова норма на разпръснати екипи

### 1.1.2 Ограниченията на съществуващите решения

**Screen sharing проблемите:**
Платформи като Zoom, Google Meet и Discord предлагат screen sharing, но с критични недостатъци:

- **Качество на видеото**: Компресията за screen share деградира качеството до 720p или по-ниско
- **Audio echo**: Звукът преминава през микрофона, създавайки ехо и artifacts
- **Латентност**: Забавянето при screen sharing е 200-500ms, видимо при динамични сцени
- **Bandwidth**: Screen sharing изисква 3-5 Mbps upload от host-а, недостъпно за много потребители

**Ограничения на комерсиалните платформи:**
- Watch2Gether, Metastream, Hyperbeam са ограничени до стрийминг услуги (Netflix, YouTube)
- **Липса на контрол**: Не можете да гледате собствени видео файлове
- **Privacy**: Метаданните за гледане се съхраняват на външни сървъри
- **Vendor lock-in**: Зависимост от external услуги и техните API ограничения

## 1.2 Потребителски сценарии

### 1.2.1 Семейства разделени от разстояние

**Сценарий: Бабата и внуците**
> Баба Мария живее в София, а нейните внуци са в Германия. Всяка неделя те искат да гледат заедно български филми и семейни видеа. WatchTogether позволява на внуците да качат семейни записи (кръщения, сватби, екскурзии) с български субтитри и да ги гледат синхронно, докато разговарят по видео чат.

**Решени проблеми:**
- Качване на лични видео файлове (не само стрийминг)
- Субтитри на български език за по-възрастни зрители
- Синхронно преживяване без технически умения

### 1.2.2 COVID-19 и социална изолация

**Сценарий: Приятели в lockdown**
> По време на пандемията, група приятели не могат да се събират физически. Искат да запазят традицията си за петъчни филмови вечери. С WatchTogether създават частна стая, качват филм или използват Google Drive линк, и гледат заедно, докато разговарят.

**Решени проблеми:**
- Нулева техническа настройка - click and watch
- Поддръжка на Google Drive за споделени видеа
- Real-time синхронизация на play/pause/seek
- Управление на участниците (kick неканени)

### 1.2.3 Дистанционни екипи и корпоративно обучение

**Сценарий: Онбординг на нов служител**
> IT компания с разпределен екип трябва да обучи нов developer. Имат видео уроци на български за вътрешни процеси. HR качва видеата в WatchTogether, създава стая и провежда интерактивна сесия където може да пауза, обяснява и отговаря на въпроси в реално време.

**Решени проблеми:**
- Частни корпоративни видеа (не публични в YouTube)
- Контрол на достъпа (само служители с линк)
- Self-hosted опция за максимална сигурност

### 1.2.4 Студенти и учебни материали

**Сценарий: Групово учене**
> Студенти по медицина трябва да анализират записи на операции. Качват видеото в WatchTogether, гледат заедно и един от тях (host) може да паузира в критични моменти за дискусия.

**Решени проблеми:**
- Точна синхронизация (до 100ms) за критично съдържание
- Seek контрол за преглед на конкретни моменти
- Субтитри за терминология на различни езици

### 1.2.5 Филмови клубове и дискусии

**Сценарий: Виртуален филмов клуб**
> Група филмови ентусиасти организира месечни прожекции с последваща дискусия. Създават стая в WatchTogether, качват independent филми или документални и гледат синхронно преди live дискусия.

**Решени проблеми:**
- Поддръжка на independent съдържание (не само mainstream)
- Persistent rooms - стаята остава активна за последваща дискусия
- Queue функционалност (в бъдеще) за няколко филма наред

## 1.3 Анализ на пазара и конкуренти

### 1.3.1 Категории платформи

Пазарът на синхронизирано гледане се дели на **три архитектурни подхода**:

#### A. Peer-to-Peer (P2P) платформи

**Примери:** FileParty, Video Party

**Предимства:**
- Максимална privacy - файловете не минават през сървър
- Нулеви разходи за bandwidth на оператора
- Пълна конфиденциалност

**Недостатъци:**
- Проблеми с NAT/firewall в корпоративни мрежи
- Зависимост от peer connectivity
- Изисква и двамата участници да имат добър upload

**Случаи на употреба:** Споделяне на чувствително съдържание

#### B. Server-Based координация

**Примери:** Watch2Gether, Metastream, Hyperbeam, TwoSeven

**Предимства:**
- Универсална съвместимост - работи навсякъде
- Reliable sync дори при лош интернет
- Лесна употреба - zero setup

**Недостатъци:**
- Метаданните се съхраняват на външни сървъри
- Ограничени до поддържани стрийминг услуги (Netflix, YouTube)
- **Не поддържат собствени видео файлове**

**Случаи на употреба:** Casual гледане на стрийминг съдържание

#### C. Self-Hosted решения

**Примери:** Jellyfin + SyncPlay, OpenTogetherTube, Syncplay

**Предимства:**
- Пълен контрол и privacy
- Неограничено съдържание
- Customization

**Недостатъци:**
- Изисква технически умения
- Разходи за server infrastructure
- Сложна първоначална настройка

**Случаи на употреба:** Tech-savvy потребители, корпоративни среди

### 1.3.2 Детайлно сравнение на конкуренти

| Платформа | Архитектура | Собствени файлове | HLS/Transcode | Субтитри | Self-Hosted | Privacy |
|-----------|------------|-------------------|---------------|----------|-------------|---------|
| **Watch2Gether** | Server | ❌ | ❌ | Частично | ❌ | Средна |
| **Metastream** | Extension | ❌ | ❌ | ❌ | ❌ | Добра |
| **Hyperbeam** | Server-side browser | ❌ | ❌ | ❌ | ❌ | Ниска |
| **FileParty** | P2P | ✅ | ❌ | ❌ | N/A | Висока |
| **Jellyfin** | Self-hosted | ✅ | ✅ | ✅ | ✅ | Максимална |
| **OpenTogetherTube** | Self-hosted | Частично | ❌ | ❌ | ✅ | Висока |
| **WatchTogether** | **Hybrid** | **✅** | **✅** | **✅** | **✅** | **Висока** |

### 1.3.3 Ключови диференциатори на WatchTogether

**1. Hybrid архитектура**
```
┌─────────────────────────────────────────────┐
│   Self-Hosted опция     │  Cloud-ready      │
│   (Jellyfin-like)       │  (Watch2Gether)   │
├─────────────────────────┼───────────────────┤
│ - Пълна privacy         │ - Лесна употреба  │
│ - Unlimited storage     │ - Zero setup      │
│ - Corporate deployment  │ - Public access   │
└─────────────────────────┴───────────────────┘
              WatchTogether = Best of Both
```

**2. Google Drive интеграция**
- **Уникална функционалност**: Direct streaming от Google Drive споделени линкове
- **Практическа стойност**: Потребителите вече съхраняват видеа в Google Drive (15GB free)
- **Bandwidth оптимизация**: Не се качва на нашия сървър, streaming директно от Google

**3. HLS транскодиране с FFmpeg**
- **Adaptive quality**: Автоматично switching между 1080p, 720p, 480p, 360p
- **Bandwidth efficiency**: Потребители с бавен интернет получават ниско качество автоматично
- **Mobile friendly**: HLS е industry standard за mobile streaming

**4. WebVTT субтитри**
- **Multi-language поддръжка**: Неограничен брой субтитри на всякакви езици
- **User-uploaded**: Потребителите качват свои .vtt файлове
- **Critical за български пазар**: Голяма част от съдържанието е на чужди езици

**5. Real-time синхронизация с Phoenix Channels**
- **Sub-100ms latency**: WebSocket базирана комуникация
- **Scalable**: Elixir/Erlang архитектура поддържа милиони concurrent connections
- **Reliable**: Automatic reconnection, state recovery

**6. Room management и permissions**
- **Host controls**: Kick функционалност за премахване на unwanted participants
- **Private rooms**: UUID-based room IDs, impossible to guess
- **Persistent rooms**: Стаите остават активни (за разлика от Metastream)

### 1.3.4 Технологични предимства

**Защо Elixir/Phoenix вместо Node.js?**

| Характеристика | Node.js (Standard) | Elixir/Phoenix (WatchTogether) |
|----------------|--------------------|---------------------------------|
| Concurrent users | 10,000 (typical) | **2,000,000** (per server) |
| WebSocket latency | 50-200ms | **10-50ms** |
| Fault tolerance | Process crash = server restart | **Process crash изолиран** |
| Deployment complexity | Средна | **Ниска (single binary)** |
| Vertical scaling | Limited | **Near-linear до 100+ cores** |

**Защо PostgreSQL вместо MongoDB?**
- **Relational integrity**: Foreign keys guarantee консистентност
- **JSONB support**: Flexibility на NoSQL + ACID гаранции
- **Mature ecosystem**: Proven reliability в production
- **GIN indices**: Бързо търсене в JSONB metadata

**Защо Vanilla JS вместо React/Vue?**
- **Zero dependencies**: Няма breaking changes от framework updates
- **Instant load**: Не се изтегля 200KB+ framework код
- **Performance**: Direct DOM manipulation за критични UI updates
- **Maintainability**: По-лесно за разбиране и debug

## 1.4 Конкурентни предимства - обобщение

### За крайни потребители:
✅ **Собствени видео файлове** - Upload MP4 или link от Google Drive
✅ **Субтитри** - Качвайте .vtt файлове на всякакви езици
✅ **Безплатно** - Open source, self-hosted опция
✅ **Privacy** - Self-hosted = пълен контрол на данните
✅ **Responsive** - Работи на desktop, tablet, mobile
✅ **Cloudflare Tunnel** - Публичен достъп без port forwarding

### За разработчици:
✅ **Open Source** - MIT License, fork and customize
✅ **Modern stack** - Elixir/Phoenix/PostgreSQL
✅ **Docker support** - Easy deployment
✅ **API documentation** - REST API за интеграции
✅ **Extensible** - Plugin система в бъдеще

### За организации:
✅ **Self-hosted** - Deploy on internal infrastructure
✅ **SSO integration** - LDAP/OAuth support (roadmap)
✅ **Audit logs** - Compliance tracking
✅ **Bandwidth control** - On-premise = no external bandwidth
✅ **Customization** - White-label deployment опция

---

## 1.5 Обосновка на архитектурните решения

### 1.5.1 Локално файлово съхранение (Local File Storage)

**Образователна цел и техническа демонстрация:**

Решението да се използва локално файлово съхранение вместо cloud storage (S3, Google Cloud Storage) е взето с цел демонстрация на специфични възможности на Elixir и BEAM VM:

- **Elixir File Module**: Директна работа с файловата система чрез `File.read!/1`, `File.write/2` и `File.stream!/1` демонстрира функционалния подход към I/O операции
- **BEAM I/O процеси**: Всяка файлова операция се изпълнява в отделен процес, което демонстрира изолацията и fault tolerance на BEAM
- **Self-contained deployment**: Приложението може да бъде клонирано и стартирано без зависимости от external услуги, което улеснява образователните цели и експериментирането

**Предимства за учебни цели:**
```elixir
# Пример: Streaming на файл с backpressure
def stream_video(path) do
  File.stream!(path, [], 2048)
  |> Stream.map(&process_chunk/1)
  |> Enum.into(socket)
end
```

Този подход илюстрира как BEAM scheduler-ът управлява I/O bound операции без да блокира други процеси.

**Ограничения:**
- Не поддържа horizontal scaling (файловете са на един сървър)
- Липса на geographic distribution
- Backup и redundancy изискват external решения

---

### 1.5.2 Vanilla JavaScript вместо Frontend Framework

**Дълбоко разбиране на протоколите:**

Използването на Vanilla JavaScript (ES6+) вместо React, Vue или Svelte е съзнателно решение за демонстрация на:

- **Phoenix Channels протокол**: Директна работа с WebSocket API и Phoenix Socket библиотеката без абстракции
- **Event loop оптимизация**: Ръчно управление на event listeners, debouncing и throttling без framework overhead
- **Минимални dependencies**: Проектът използва само Plyr.js и HLS.js, без build-time transpilation сложност

**Техническа демонстрация:**
```javascript
// Директна работа с Phoenix Channels
const socket = new Socket("/socket", {
  params: { token: window.userToken }
});

channel.on("playback_event", (payload) => {
  if (payload.event === "play") {
    player.play();
  }
});
```

Този код демонстрира:
- Ясна връзка между backend Phoenix Channels и frontend event handling
- Липса на framework abstraction слоеве
- Директен контрол върху event propagation

**Предимства:**
- Образователна стойност: студентите виждат "под капака" как работи WebSocket комуникация
- Performance: Липса на virtual DOM overhead
- Малък bundle size: ~50KB vs. React (~140KB)

**Ограничения:**
- State management сложност при скалиране
- Липса на reactivity система
- По-голяма вероятност за code duplication

---

### 1.5.3 Транскодиране на същата машина (Same-machine Transcoding)

**Демонстрация на Elixir/OTP concurrency:**

Използването на Oban за background job processing и FFmpeg транскодиране на същия сървър демонстрира:

- **GenServer supervision trees**: Всеки transcode job е изолиран процес с собствен state
- **BEAM scheduler resilience**: CPU-intensive операции не блокират WebSocket connections благодарение на преemptive scheduling
- **Error recovery**: Crash на transcode процес не засяга останалата система

**Пример - Oban Worker:**
```elixir
defmodule WatchTogether.Workers.TranscodeWorker do
  use Oban.Worker, queue: :transcode, max_attempts: 3

  @impl Oban.Worker
  def perform(%Oban.Job{args: %{"video_id" => video_id}}) do
    video = Videos.get_video!(video_id)

    # FFmpeg transcode в isolation
    result = Transcoder.transcode_to_hls(video.storage_path)

    case result do
      {:ok, manifest_path} ->
        Videos.update_video(video, %{status: "ready", manifest_path: manifest_path})
        :ok
      {:error, reason} ->
        {:error, reason}  # Oban ще retry автоматично
    end
  end
end
```

**Демонстрирани концепции:**
- **Pattern matching**: `{:ok, _}` vs `{:error, _}` handling
- **Immutability**: Video struct не се мутира, създава се нова версия
- **Supervision**: Oban наблюдава worker процесите и ги рестартира при грешка
- **Concurrency**: Множество transcode jobs могат да се изпълняват паралелно

**Предимства:**
- Нулева external зависимост за transcode infrastructure
- Демонстрация на BEAM process isolation
- Fault tolerance: crash на FFmpeg процес не crash-ва Phoenix сървъра

**Ограничения:**
- CPU-intensive операции консумират сървърни ресурси
- Не може да се scale horizontally (transcode jobs са на един сървър)
- Latency: Transcode blocking може да забави други операции при лимитиран CPU

---

### 1.5.4 Elixir-специфични характеристики

**Pattern Matching във валидация:**
```elixir
def upload_video(%{"file" => file, "title" => title}) when byte_size(title) > 0 do
  with {:ok, path} <- save_file(file),
       {:ok, metadata} <- extract_metadata(path),
       {:ok, video} <- create_video_record(title, path, metadata) do
    {:ok, video}
  else
    {:error, :invalid_format} -> {:error, "Unsupported video format"}
    {:error, reason} -> {:error, reason}
  end
end
```

**Functional pipelines:**
```elixir
def get_user_videos(user_id) do
  user_id
  |> Videos.list_videos_by_user()
  |> Enum.filter(&(&1.status == "ready"))
  |> Enum.sort_by(&(&1.inserted_at), {:desc, DateTime})
  |> Enum.take(20)
end
```

**Concurrency с GenServer:**
```elixir
defmodule WatchTogether.RoomPresence do
  use GenServer

  def handle_cast({:user_joined, room_id, user_id}, state) do
    new_state = Map.update(state, room_id, [user_id], &[user_id | &1])
    broadcast_presence_update(room_id, new_state[room_id])
    {:noreply, new_state}
  end
end
```

Тези примери демонстрират основни Elixir концепции:
- **Immutability**: Няма mutation, всяка операция връща нова структура
- **Pattern matching**: Destructuring на параметри директно в function head
- **Functional composition**: Pipeline оператор `|>` за четим код
- **Message passing**: GenServer за state management без shared memory

\newpage

# 2. АРХИТЕКТУРА НА СИСТЕМАТА

## 2.1 Обща архитектура

Системата следва класическа client-server архитектура с real-time комуникация чрез WebSocket.

```
┌────────────────────────────────────────────────────────────────┐
│                        CLIENT LAYER                            │
├────────────────────────────────────────────────────────────────┤
│                                                                │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐        │
│  │   Vite Dev   │  │   Plyr.js    │  │   HLS.js     │        │
│  │   Server     │  │ Video Player │  │  Streaming   │        │
│  └──────────────┘  └──────────────┘  └──────────────┘        │
│                                                                │
│  ┌──────────────────────────────────────────────────────┐    │
│  │         JavaScript Application (ES6+)                │    │
│  │  - Authentication  - Video Management                │    │
│  │  - Room Management - Real-time Sync                  │    │
│  └──────────────────────────────────────────────────────┘    │
│                                                                │
└────────────────────────────────────────────────────────────────┘
                              │
                              │ HTTP / WebSocket
                              ▼
┌────────────────────────────────────────────────────────────────┐
│                      APPLICATION LAYER                         │
├────────────────────────────────────────────────────────────────┤
│                                                                │
│  ┌──────────────────────────────────────────────────────┐    │
│  │          Phoenix Web Framework (Elixir)              │    │
│  │                                                       │    │
│  │  ┌────────────┐  ┌────────────┐  ┌────────────┐    │    │
│  │  │  REST API  │  │  Channels  │  │    Auth    │    │    │
│  │  │ Controllers│  │  (WebSocket)│  │   (JWT)    │    │    │
│  │  └────────────┘  └────────────┘  └────────────┘    │    │
│  │                                                       │    │
│  │  ┌────────────┐  ┌────────────┐  ┌────────────┐    │    │
│  │  │   Videos   │  │   Rooms    │  │   Users    │    │    │
│  │  │  Context   │  │  Context   │  │  Context   │    │    │
│  │  └────────────┘  └────────────┘  └────────────┘    │    │
│  └──────────────────────────────────────────────────────┘    │
│                                                                │
└────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌────────────────────────────────────────────────────────────────┐
│                        DATA LAYER                              │
├────────────────────────────────────────────────────────────────┤
│                                                                │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐        │
│  │  PostgreSQL  │  │  File System │  │ Google Drive │        │
│  │   Database   │  │  (Videos)    │  │   Storage    │        │
│  └──────────────┘  └──────────────┘  └──────────────┘        │
│                                                                │
└────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌────────────────────────────────────────────────────────────────┐
│                    BACKGROUND JOBS                             │
├────────────────────────────────────────────────────────────────┤
│                                                                │
│  ┌──────────────────────────────────────────────────────┐    │
│  │              Oban Job Processing                     │    │
│  │  - HLS Transcoding (FFmpeg)                          │    │
│  │  - File Cleanup                                      │    │
│  │  - Database Maintenance                              │    │
│  └──────────────────────────────────────────────────────┘    │
│                                                                │
└────────────────────────────────────────────────────────────────┘
```

## 1.2 Компонентна архитектура

### 1.2.1 Frontend компоненти

**Основни модули:**

1. **auth.js** - Управление на аутентикация
   - Съхранява JWT токен в localStorage
   - Проверка на валидност на токен
   - Login/Logout функционалност

2. **api.js** - HTTP API комуникация
   - RESTful API заявки
   - Автоматично добавяне на auth headers
   - Error handling

3. **socket.js** - WebSocket комуникация
   - Phoenix Socket свързване
   - Channel management
   - Event broadcasting

4. **player.js** - Видео плейър
   - Plyr.js инициализация
   - HLS.js интеграция
   - Subtitle управление

5. **main.js** - Основна апликационна логика
   - UI state management
   - Event listeners
   - Room synchronization

6. **ui.js** - UI компоненти
   - Render functions
   - DOM manipulation
   - User feedback

### 1.2.2 Backend компоненти

**Phoenix Contexts:**

1. **WatchTogether.Auth**
   - User регистрация и аутентикация
   - JWT token генериране
   - Password hashing (Bcrypt)

2. **WatchTogether.Videos**
   - Видео качване и съхранение
   - Metadata управление
   - Transcode job scheduling

3. **WatchTogether.Rooms**
   - Room CRUD операции
   - Member management
   - Host permissions

4. **WatchTogether.Subtitles**
   - Субтитри качване
   - Format validation (WebVTT)
   - Language management

**Phoenix Channels:**

1. **RoomChannel**
   - User присъединяване/напускане
   - Play/Pause/Seek синхронизация
   - Kick functionality

## 1.3 Поток от данни

### 1.3.1 Качване на видео

```
User Action (Upload)
       │
       ▼
Frontend: File selection
       │
       ▼
API POST /api/videos
       │
       ▼
Backend: Save metadata to DB
       │
       ▼
File System: Store video file
       │
       ▼
Oban: Schedule transcode job
       │
       ▼
FFmpeg: Generate HLS manifest
       │
       ▼
DB: Update video status to "ready"
```

### 1.3.2 Създаване на стая

```
User clicks "Create Room"
       │
       ▼
API POST /api/rooms
       │
       ▼
Backend: Create room record
       │
       ▼
WebSocket: Connect to room channel
       │
       ▼
Backend: Add user to room_members
       │
       ▼
Broadcast: "user_joined" event
       │
       ▼
All clients: Update participant list
```

### 1.3.3 Синхронизация на възпроизвеждане

```
User A clicks Play
       │
       ▼
Player: Trigger "play" event
       │
       ▼
WebSocket: Push "play" event
       │
       ▼
Backend: Broadcast to all users
       │
       ▼
User B, C, D: Receive "play" event
       │
       ▼
Their players: Start playback at time X
```

\newpage

# 2. БАЗА ДАННИ

## 2.1 Entity-Relationship диаграма

```
┌─────────────────────┐
│       USERS         │
│ ─────────────────── │
│ • id (UUID) PK      │
│ • email (UNIQUE)    │
│ • password_hash     │
│ • role              │
│ • storage_quota     │
│ • storage_used      │
└─────────────────────┘
          │
          │ 1:N (uploaded_by)
          ▼
┌─────────────────────┐
│       VIDEOS        │
│ ─────────────────── │
│ • id (BIGINT) PK    │
│ • uuid (UUID)       │
│ • title             │
│ • storage_path      │
│ • manifest_path     │
│ • uploaded_by_id FK │
│ • status            │
│ • storage_type      │
│ • google_drive_url  │
└─────────────────────┘
          │
          ├──────┬──────┐
          │      │      │
    1:N   │  1:N │  1:N │
          ▼      ▼      ▼
┌──────────┐ ┌────────┐ ┌────────┐
│SUBTITLES │ │TRANSCOD│ │ ROOMS  │
│          │ │  ES    │ │        │
└──────────┘ └────────┘ └────────┘
                           │
                           │ 1:N
                           ▼
                    ┌──────────────┐
                    │ROOM_MEMBERS  │
                    │              │
                    └──────────────┘
```

## 2.2 Таблици

### 2.2.1 USERS

**Описание:** Съхранява информация за регистрираните потребители.

| Колона | Тип | Описание |
|--------|-----|----------|
| id | UUID | Primary key |
| email | VARCHAR | Уникален email адрес |
| password_hash | VARCHAR | Bcrypt хеш на паролата |
| role | VARCHAR | "user" или "admin" |
| storage_quota_bytes | BIGINT | Максимална квота за съхранение |
| storage_used_bytes | BIGINT | Използвано пространство |
| inserted_at | TIMESTAMPTZ | Дата на създаване |
| updated_at | TIMESTAMPTZ | Дата на последна промяна |

**Индекси:**
- PRIMARY KEY на `id`
- UNIQUE INDEX на `email`

**Релации:**
- HAS MANY `videos` (uploaded_by_id)
- HAS MANY `rooms` (host_user_id)
- HAS MANY `room_members` (user_id)

---

### 2.2.2 VIDEOS

**Описание:** Метаданни за качените видео файлове.

| Колона | Тип | Описание |
|--------|-----|----------|
| id | BIGINT | Primary key (auto-increment) |
| uuid | UUID | Уникален идентификатор |
| title | VARCHAR(255) | Заглавие на видеото |
| storage_path | VARCHAR(1024) | Път до оригиналния файл |
| manifest_path | VARCHAR(1024) | Път до HLS manifest (.m3u8) |
| mime_type | VARCHAR | MIME тип (video/mp4) |
| duration_seconds | INTEGER | Продължителност |
| size_bytes | BIGINT | Размер на файла |
| uploaded_by_id | UUID | FK към users.id |
| status | VARCHAR | "uploaded", "transcoding", "ready", "failed" |
| checksum | VARCHAR | MD5 checksum |
| metadata | JSONB | Допълнителни данни |
| is_public | BOOLEAN | Публичен достъп |
| storage_type | VARCHAR | "local" или "google_drive" |
| google_drive_url | TEXT | Google Drive споделен линк |
| inserted_at | TIMESTAMPTZ | Дата на качване |
| updated_at | TIMESTAMPTZ | Дата на промяна |

**Индекси:**
- PRIMARY KEY на `id`
- UNIQUE INDEX на `uuid`
- INDEX на `uploaded_by_id`
- INDEX на `status`
- INDEX на `inserted_at`

**Релации:**
- BELONGS TO `users` (uploaded_by_id)
- HAS MANY `subtitles` (video_id)
- HAS MANY `transcodes` (video_id)
- HAS MANY `rooms` (video_id)

---

### 2.2.3 SUBTITLES

**Описание:** Субтитри за видеата в WebVTT формат.

| Колона | Тип | Описание |
|--------|-----|----------|
| id | UUID | Primary key |
| video_id | BIGINT | FK към videos.id |
| language | VARCHAR(16) | ISO код на език (bg, en) |
| label | VARCHAR | Етикет ("Български") |
| storage_path | VARCHAR | Път до .vtt файла |
| size_bytes | BIGINT | Размер на файла |
| inserted_at | TIMESTAMPTZ | Дата на качване |
| updated_at | TIMESTAMPTZ | Дата на промяна |

**Индекси:**
- PRIMARY KEY на `id`
- INDEX на `video_id`

**Релации:**
- BELONGS TO `videos` (video_id)

**Cascade:** ON DELETE CASCADE - при изтриване на видео се изтриват субтитрите

---

### 2.2.4 ROOMS

**Описание:** Виртуални стаи за синхронизирано гледане.

| Колона | Тип | Описание |
|--------|-----|----------|
| id | UUID | Primary key |
| video_id | BIGINT | FK към videos.id |
| host_user_id | UUID | FK към users.id (създател) |
| is_live | BOOLEAN | Дали стаята е активна |
| mode | VARCHAR | "host-driven" или "democratic" |
| metadata | JSONB | Допълнителни настройки |
| inserted_at | TIMESTAMPTZ | Дата на създаване |
| updated_at | TIMESTAMPTZ | Дата на промяна |

**Индекси:**
- PRIMARY KEY на `id`
- INDEX на `host_user_id`

**Релации:**
- BELONGS TO `videos` (video_id)
- BELONGS TO `users` (host_user_id)
- HAS MANY `room_members` (room_id)

---

### 2.2.5 ROOM_MEMBERS

**Описание:** Членове на стаите.

| Колона | Тип | Описание |
|--------|-----|----------|
| id | BIGINT | Primary key |
| room_id | UUID | FK към rooms.id |
| user_id | UUID | FK към users.id |
| role | VARCHAR | "host" или "participant" |
| joined_at | TIMESTAMPTZ | Кога се присъедини |

**Индекси:**
- PRIMARY KEY на `id`
- INDEX на `room_id`
- INDEX на `user_id`

**Релации:**
- BELONGS TO `rooms` (room_id)
- BELONGS TO `users` (user_id)

**Cascade:** ON DELETE CASCADE за room_id и user_id

\newpage

# 3. API ДОКУМЕНТАЦИЯ

## 3.1 Аутентикация

Всички защитени endpoint-и изискват JWT токен в Authorization header:
```
Authorization: Bearer <jwt_token>
```

### 3.1.1 POST /api/auth/register

**Описание:** Регистрация на нов потребител.

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "securepassword123"
}
```

**Response (201 Created):**
```json
{
  "data": {
    "id": "uuid-here",
    "email": "user@example.com",
    "token": "jwt-token-here"
  }
}
```

**Errors:**
- 400: Email already exists
- 422: Invalid email format or weak password

---

### 3.1.2 POST /api/auth/login

**Описание:** Вход в системата.

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "securepassword123"
}
```

**Response (200 OK):**
```json
{
  "data": {
    "id": "uuid-here",
    "email": "user@example.com",
    "token": "jwt-token-here"
  }
}
```

**Errors:**
- 401: Invalid credentials
- 404: User not found

---

### 3.1.3 POST /api/auth/logout

**Описание:** Изход от системата (client-side token deletion).

**Response (200 OK):**
```json
{
  "data": {
    "message": "Logged out successfully"
  }
}
```

---

### 3.1.4 GET /api/auth/me

**Описание:** Получаване на информация за текущия потребител.

**Headers:** Изисква Authorization token

**Response (200 OK):**
```json
{
  "data": {
    "id": "uuid-here",
    "email": "user@example.com",
    "role": "user",
    "storage_quota_bytes": 10737418240,
    "storage_used_bytes": 2147483648
  }
}
```

**Errors:**
- 401: Unauthorized (invalid or missing token)

---

## 3.2 Видеа

### 3.2.1 GET /api/videos

**Описание:** Списък с всички видеа на текущия потребител.

**Headers:** Изисква Authorization token

**Response (200 OK):**
```json
{
  "data": [
    {
      "id": 1,
      "uuid": "uuid-here",
      "title": "My Video",
      "duration_seconds": 3600,
      "size_bytes": 1073741824,
      "status": "ready",
      "storage_type": "local",
      "manifest_path": "/path/to/manifest.m3u8",
      "inserted_at": "2026-01-05T10:30:00Z"
    }
  ]
}
```

---

### 3.2.2 GET /api/videos/:id

**Описание:** Детайли за конкретно видео.

**Headers:** Изисква Authorization token

**Response (200 OK):**
```json
{
  "data": {
    "id": 1,
    "uuid": "uuid-here",
    "title": "My Video",
    "storage_path": "/uploads/video_123.mp4",
    "manifest_path": "/uploads/video_123.m3u8",
    "mime_type": "video/mp4",
    "duration_seconds": 3600,
    "size_bytes": 1073741824,
    "status": "ready",
    "storage_type": "local",
    "google_drive_url": null,
    "metadata": {},
    "inserted_at": "2026-01-05T10:30:00Z"
  }
}
```

**Errors:**
- 404: Video not found
- 403: Forbidden (not owner)

---

### 3.2.3 POST /api/videos

**Описание:** Качване на ново видео.

**Headers:**
- Authorization token
- Content-Type: multipart/form-data

**Request Body (Form Data):**
- `video`: Видео файл (MP4)
- `title`: Заглавие
- `storage_type`: "local" или "google_drive"
- `google_drive_url`: (optional) Google Drive линк

**Response (201 Created):**
```json
{
  "data": {
    "id": 1,
    "uuid": "uuid-here",
    "title": "My Video",
    "status": "uploaded",
    "storage_type": "local"
  }
}
```

**Errors:**
- 400: Invalid file format
- 413: File too large
- 422: Missing required fields

---

### 3.2.4 DELETE /api/videos/:id

**Описание:** Изтриване на видео.

**Headers:** Изисква Authorization token

**Response (204 No Content)**

**Errors:**
- 404: Video not found
- 403: Forbidden (not owner)

---

## 3.3 Стаи

### 3.3.1 POST /api/rooms

**Описание:** Създаване на нова стая.

**Headers:** Изисква Authorization token

**Request Body:**
```json
{
  "video_id": 1
}
```

**Response (201 Created):**
```json
{
  "data": {
    "room_id": "uuid-here",
    "video": {
      "id": 1,
      "title": "My Video",
      "manifest_path": "/uploads/video_123.m3u8"
    },
    "is_host": true
  }
}
```

**Errors:**
- 404: Video not found
- 422: Invalid video_id

---

### 3.3.2 GET /api/rooms/:id

**Описание:** Информация за стая.

**Headers:** Изисква Authorization token

**Response (200 OK):**
```json
{
  "data": {
    "id": "room-uuid",
    "video": {
      "id": 1,
      "title": "My Video",
      "manifest_path": "/uploads/video_123.m3u8",
      "storage_type": "local"
    },
    "host_user_id": "user-uuid",
    "is_live": true,
    "member_count": 5
  }
}
```

**Errors:**
- 404: Room not found

---

### 3.3.3 GET /api/rooms/:room_id/members

**Описание:** Списък с участниците в стаята.

**Headers:** Изисква Authorization token

**Response (200 OK):**
```json
{
  "data": [
    {
      "user_id": "uuid-1",
      "email": "user1@example.com",
      "role": "host",
      "joined_at": "2026-01-05T10:30:00Z"
    },
    {
      "user_id": "uuid-2",
      "email": "user2@example.com",
      "role": "participant",
      "joined_at": "2026-01-05T10:35:00Z"
    }
  ]
}
```

---

## 3.4 Субтитри

### 3.4.1 GET /api/videos/:video_id/subtitles

**Описание:** Списък със субтитрите за видео.

**Response (200 OK):**
```json
{
  "data": [
    {
      "id": "subtitle-uuid",
      "language": "bg",
      "label": "Български",
      "storage_path": "/uploads/subtitles/1/subtitle_bg.vtt",
      "size_bytes": 12345
    }
  ]
}
```

---

### 3.4.2 POST /api/videos/:video_id/subtitles

**Описание:** Качване на субтитри.

**Headers:**
- Authorization token
- Content-Type: multipart/form-data

**Request Body (Form Data):**
- `subtitle`: .vtt файл
- `language`: ISO код (bg, en)
- `label`: Етикет ("Български")

**Response (201 Created):**
```json
{
  "data": {
    "id": "subtitle-uuid",
    "language": "bg",
    "label": "Български",
    "storage_path": "/uploads/subtitles/1/subtitle_bg.vtt"
  }
}
```

**Errors:**
- 400: Invalid file format (not WebVTT)
- 404: Video not found

---

### 3.4.3 DELETE /api/subtitles/:id

**Описание:** Изтриване на субтитри.

**Headers:** Изисква Authorization token

**Response (204 No Content)**

\newpage

# 4. WEBSOCKET СЪБИТИЯ

## 4.1 Channel: room:ROOM_ID

### 4.1.1 Присъединяване към канал

**Client -> Server:**
```javascript
channel.join()
  .receive("ok", (response) => {
    // response = {is_host: true/false, member_count: 5}
  })
```

**Response:**
```json
{
  "is_host": true,
  "member_count": 5
}
```

---

### 4.1.2 Eventi: Play

**Client -> Server:**
```javascript
channel.push("play", {time: 123.45})
```

**Server -> All Clients:**
```javascript
channel.on("play", (payload) => {
  // payload = {time: 123.45}
  player.currentTime = payload.time;
  player.play();
})
```

---

### 4.1.3 Eventi: Pause

**Client -> Server:**
```javascript
channel.push("pause", {time: 123.45})
```

**Server -> All Clients:**
```javascript
channel.on("pause", (payload) => {
  player.currentTime = payload.time;
  player.pause();
})
```

---

### 4.1.4 Eventi: Seek

**Client -> Server:**
```javascript
channel.push("seek", {time: 200.0})
```

**Server -> All Clients:**
```javascript
channel.on("seek", (payload) => {
  player.currentTime = payload.time;
})
```

---

### 4.1.5 Eventi: User Joined

**Server -> All Clients:**
```javascript
channel.on("user_joined", (payload) => {
  // payload = {user_id: "uuid-here"}
  // Update participant list
})
```

---

### 4.1.6 Eventi: User Left

**Server -> All Clients:**
```javascript
channel.on("user_left", (payload) => {
  // payload = {user_id: "uuid-here"}
  // Remove from participant list
})
```

---

### 4.1.7 Eventi: User Kicked

**Server -> Specific Client:**
```javascript
channel.on("user_kicked", (payload) => {
  // payload = {user_id: "uuid-here"}
  if (payload.user_id === currentUser.id) {
    // Redirect to home, show message
    alert("You have been kicked from the room");
    location.reload();
  }
})
```

---

### 4.1.8 Kick User (Host only)

**Client -> Server:**
```javascript
channel.push("kick_user", {user_id: "target-user-uuid"})
  .receive("ok", () => {
    console.log("User kicked successfully");
  })
  .receive("error", (err) => {
    console.error("Only host can kick users");
  })
```

\newpage

# 5. ИНСТАЛАЦИЯ И НАСТРОЙКА

## 5.1 Системни изисквания

### 5.1.1 Software

- **Elixir**: 1.14 или по-нова версия
- **Erlang/OTP**: 25 или по-нова версия
- **PostgreSQL**: 14+
- **Node.js**: 18+
- **npm**: 8+
- **FFmpeg**: 4.4+ (за транскодиране)

### 5.1.2 Hardware (минимални)

- **CPU**: 2 cores
- **RAM**: 4 GB
- **Disk**: 20 GB свободно пространство
- **Network**: 10 Mbps upload/download

### 5.1.3 Hardware (препоръчителни)

- **CPU**: 4+ cores
- **RAM**: 8+ GB
- **Disk**: 100+ GB SSD
- **Network**: 100 Mbps

---

## 5.2 Стъпки за инсталация

### 5.2.1 Клониране на проекта

```bash
git clone https://github.com/your-repo/watch-together.git
cd watch-together
```

### 5.2.2 Инсталиране на Elixir dependencies

```bash
mix deps.get
mix deps.compile
```

### 5.2.3 Конфигурация на базата данни

Създайте файл `config/dev.secret.exs`:

```elixir
import Config

config :watch_together, WatchTogether.Repo,
  username: "postgres",
  password: "your_postgres_password",
  hostname: "localhost",
  database: "watch_together_dev",
  port: 5432,
  pool_size: 10

config :watch_together, WatchTogetherWeb.Endpoint,
  secret_key_base: "generate_with_mix_phx_gen_secret"
```

Генерирайте secret key:
```bash
mix phx.gen.secret
```

### 5.2.4 Създаване на база данни

```bash
mix ecto.create
mix ecto.migrate
```

### 5.2.5 Frontend setup

```bash
cd frontend
npm install
cd ..
```

### 5.2.6 Стартиране на сървъра

```bash
mix phx.server
```

Приложението ще бъде достъпно на:
- Frontend: http://localhost:5173
- Backend API: http://localhost:4000

### 5.2.7 Cloudflare Tunnel - Публичен достъп

За да направите локалната си разработка достъпна от интернет (за тестване или споделяне), използвайте Cloudflare Tunnel.

#### 5.2.7.1 Инсталация на Cloudflare Tunnel

**Linux:**
```bash
# Download cloudflared
wget https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb
sudo dpkg -i cloudflared-linux-amd64.deb
```

**macOS:**
```bash
brew install cloudflare/cloudflare/cloudflared
```

**Windows:**
```powershell
# Download от https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/install-and-setup/installation/
```

#### 5.2.7.2 Стартиране на тунел

**За Frontend (Vite dev server):**
```bash
cloudflared tunnel --url http://localhost:5173
```

**Изход:**
```
2026-01-05T10:30:00Z INF +--------------------------------------------------------------------------------------------+
2026-01-05T10:30:00Z INF |  Your quick Tunnel has been created! Visit it at (it may take some time to be reachable): |
2026-01-05T10:30:00Z INF |  https://armed-plugins-combine-triple.trycloudflare.com                                    |
2026-01-05T10:30:00Z INF +--------------------------------------------------------------------------------------------+
```

#### 5.2.7.3 Конфигурация на CORS

За да работи правилно с Cloudflare URL, уверете се че `lib/watch_together_web/endpoint.ex` съдържа:

```elixir
plug CORSPlug, origin: [
  "http://localhost:5173",
  "https://armed-plugins-combine-triple.trycloudflare.com",  # Вашият Cloudflare URL
  ~r/https:\/\/.*\.trycloudflare\.com$/  # Позволява всички trycloudflare.com поддомейни
]
```

#### 5.2.7.4 Важни бележки

1. **URL се променя** - При всяко рестартиране на cloudflared се генерира нов URL
2. **Подходящо за development** - Не използвайте за production
3. **Rate limiting** - Cloudflare Tunnel има ограничения за free tier
4. **WebSocket поддръжка** - Работи перфектно с Phoenix Channels

#### 5.2.7.5 Постоянен тунел (Named Tunnel)

За постоянен URL (не се променя):

```bash
# Login в Cloudflare
cloudflared tunnel login

# Създаване на named tunnel
cloudflared tunnel create watch-together

# Конфигурация
cat > ~/.cloudflared/config.yml <<EOF
tunnel: watch-together
credentials-file: ~/.cloudflared/<tunnel-id>.json

ingress:
  - hostname: watchtogether.yourdomain.com
    service: http://localhost:5173
  - service: http_status:404
EOF

# Създаване на DNS запис
cloudflared tunnel route dns watch-together watchtogether.yourdomain.com

# Стартиране
cloudflared tunnel run watch-together
```

#### 5.2.7.6 Автоматично стартиране

**systemd service (Linux):**

Създайте `/etc/systemd/system/cloudflared.service`:

```ini
[Unit]
Description=Cloudflare Tunnel
After=network.target

[Service]
Type=simple
User=youruser
ExecStart=/usr/local/bin/cloudflared tunnel --url http://localhost:5173
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

Активиране:
```bash
sudo systemctl enable cloudflared
sudo systemctl start cloudflared
sudo systemctl status cloudflared
```

**Logs:**
```bash
# View tunnel logs
sudo journalctl -u cloudflared -f
```

---

## 5.3 Production deployment

### 5.3.1 Environment variables

Създайте `.env` файл:

```bash
DATABASE_URL=postgresql://user:pass@host:5432/watch_together_prod
SECRET_KEY_BASE=your-secret-key-here
PORT=4000
PHX_HOST=your-domain.com
```

### 5.3.2 Build за production

```bash
# Backend
MIX_ENV=prod mix deps.get --only prod
MIX_ENV=prod mix compile
MIX_ENV=prod mix assets.deploy
MIX_ENV=prod mix release

# Frontend
cd frontend
npm run build
cd ..
```

### 5.3.3 Стартиране в production

```bash
_build/prod/rel/watch_together/bin/watch_together start
```

\newpage

# 6. ИЗПОЛЗВАНЕ НА СИСТЕМАТА

## 6.1 Регистрация и вход

### 6.1.1 Регистрация

1. Отворете браузър на http://localhost:5173
2. Попълнете Email и Password
3. Натиснете "Register"
4. Автоматично влизате в системата

### 6.1.2 Вход

1. Попълнете Email и Password
2. Натиснете "Login"
3. Пренасочване към начална страница

---

## 6.2 Качване на видео

### 6.2.1 Локално видео

1. Натиснете "Upload Video"
2. Изберете MP4 файл от компютъра
3. Попълнете заглавие
4. Натиснете "Upload"
5. Изчакайте прогрес бара да завърши

### 6.2.2 Google Drive видео

1. Натиснете "Add Google Drive Video"
2. Вмъкнете споделен Google Drive линк
3. Попълнете заглавие
4. Натиснете "Add Video"

---

## 6.3 Качване на субтитри

1. Изберете видео от списъка
2. Натиснете "Upload Subtitle"
3. Изберете .vtt файл
4. Изберете език (bg, en, ru)
5. Натиснете "Upload"

**Формат на субтитри:** WebVTT (.vtt)

Пример:
```
WEBVTT

00:00:01.000 --> 00:00:04.000
Първи ред субтитри

00:00:05.000 --> 00:00:08.000
Втори ред субтитри
```

---

## 6.4 Създаване на стая

1. Изберете видео от списъка
2. Натиснете "Create Room"
3. Автоматично влизате в стаята като Host
4. Копирайте room кода за споделяне

---

## 6.5 Присъединяване към стая

1. Получете room код от Host
2. Въведете кода в полето "Room Code"
3. Натиснете "Join Room"
4. Автоматично се присъединявате

---

## 6.6 Управление на стая (Host)

### 6.6.1 Контрол на възпроизвеждането

- **Play**: Стартира видеото за всички
- **Pause**: Пауза за всички
- **Seek**: Премотаване синхронизирано

### 6.6.2 Премахване на участник (Kick)

1. Вижте списъка с участници
2. Натиснете "Kick" до името на участника
3. Участникът автоматично напуска стаята

---

## 6.7 Участие в стая (Participant)

### 6.7.1 Контрол на възпроизвеждането

Всички участници могат да контролират възпроизвеждането:
- Play/Pause бутони
- Seek bar (премотаване)
- Volume control

**Важно:** Всички действия се синхронизират автоматично!

### 6.7.2 Напускане на стая

Натиснете логото в горния ляв ъгъл за да напуснете стаята.

\newpage

# 7. ТЕХНИЧЕСКИ ДЕТАЙЛИ

## 7.1 Видео транскодиране

### 7.1.1 HLS формат

Системата автоматично транскодира MP4 файлове в HLS (HTTP Live Streaming) формат за адаптивно качество.

**Процес:**
1. User качва MP4 файл
2. Oban job се създава
3. FFmpeg транскодира в HLS
4. Генерират се multiple качества:
   - 1080p (high)
   - 720p (medium)
   - 480p (low)
   - 360p (very low)

### 7.1.2 FFmpeg команди

```bash
# Generate HLS playlist
ffmpeg -i input.mp4 \
  -codec: copy \
  -start_number 0 \
  -hls_time 10 \
  -hls_list_size 0 \
  -f hls \
  output.m3u8

# Multiple qualities
ffmpeg -i input.mp4 \
  -filter_complex \
  "[0:v]split=4[v1][v2][v3][v4]; \
   [v1]scale=w=1920:h=1080[v1out]; \
   [v2]scale=w=1280:h=720[v2out]; \
   [v3]scale=w=854:h=480[v3out]; \
   [v4]scale=w=640:h=360[v4out]" \
  -map "[v1out]" -c:v:0 libx264 -b:v:0 5M \
  -map "[v2out]" -c:v:1 libx264 -b:v:1 3M \
  -map "[v3out]" -c:v:2 libx264 -b:v:2 1.5M \
  -map "[v4out]" -c:v:3 libx264 -b:v:3 800K \
  -var_stream_map "v:0 v:1 v:2 v:3" \
  -master_pl_name master.m3u8 \
  -f hls -hls_time 6 -hls_list_size 0 \
  stream_%v.m3u8
```

---

## 7.2 Real-time синхронизация

### 7.2.1 WebSocket protocol

Използва Phoenix Channels с WebSocket transport:

```javascript
// Connection
const socket = new Socket("/socket", {
  params: {userToken: token}
});
socket.connect();

// Join channel
const channel = socket.channel("room:ROOM_ID", {
  user_id: currentUser.id
});

channel.join()
  .receive("ok", (resp) => {
    console.log("Joined successfully", resp);
  })
  .receive("error", (resp) => {
    console.log("Unable to join", resp);
  });
```

### 7.2.2 Event синхронизация

**Предотвратяване на event loops:**

```javascript
let isSyncing = false;

// Sending event
player.addEventListener("play", () => {
  if (isSyncing) {
    isSyncing = false;
    return;
  }
  channel.push("play", {time: player.currentTime});
});

// Receiving event
channel.on("play", (payload) => {
  isSyncing = true; // Prevent loop
  player.currentTime = payload.time;
  player.play();
});
```

---

## 7.3 Аутентикация и сигурност

### 7.3.1 JWT Tokens

**Структура:**
```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.
eyJ1c2VyX2lkIjoidXVpZC1oZXJlIiwiZW1haWwiOiJ1c2VyQGV4YW1wbGUuY29tIiwiZXhwIjoxNzA2MjAwMDAwfQ.
signature-here
```

**Payload:**
```json
{
  "user_id": "uuid-here",
  "email": "user@example.com",
  "exp": 1706200000
}
```

**Експирация:** 7 дни от създаване

### 7.3.2 Password hashing

**Bcrypt с cost factor 12:**

```elixir
# Hashing
password_hash = Bcrypt.hash_pwd_salt("password123")

# Verification
Bcrypt.verify_pass("password123", password_hash)
# => true
```

### 7.3.3 CORS Policy

```elixir
plug CORSPlug, origin: [
  "http://localhost:5173",
  "https://your-domain.trycloudflare.com",
  ~r/https:\/\/.*\.trycloudflare\.com$/
]
```

---

## 7.4 File Storage

### 7.4.1 Локално съхранение

**Структура:**
```
priv/static/uploads/
├── video_1.mp4
├── video_1.m3u8
├── video_1_720p/
│   ├── segment0.ts
│   ├── segment1.ts
│   └── ...
└── subtitles/
    └── 1/
        ├── subtitle_bg.vtt
        └── subtitle_en.vtt
```

### 7.4.2 Google Drive интеграция

**Direct streaming:**
- User предоставя споделен линк
- Frontend извлича direct download URL
- HLS.js зарежда директно от Google Drive

**Format на линк:**
```
https://drive.google.com/file/d/FILE_ID/view?usp=sharing

Преобразува се в:
https://drive.google.com/uc?export=download&id=FILE_ID
```

---

## 7.5 Производителност

### 7.5.1 Database индекси

**Критични индекси:**
- `users.email` (UNIQUE)
- `videos.uploaded_by_id`
- `videos.status`
- `room_members.room_id`
- `room_members.user_id`

**JSONB индекси:**
```sql
CREATE INDEX idx_videos_metadata ON videos USING GIN (metadata);
CREATE INDEX idx_playback_events_data ON playback_events USING GIN (event_data);
```

### 7.5.2 Connection pooling

**Ecto configuration:**
```elixir
config :watch_together, WatchTogether.Repo,
  pool_size: 10,
  queue_target: 50,
  queue_interval: 1000
```

### 7.5.3 Caching strategy

**ETS caching за active rooms:**
```elixir
# Cache room state in ETS
:ets.new(:room_cache, [:named_table, :public, :set])
:ets.insert(:room_cache, {room_id, room_state})
```

\newpage

# 8. UML ДИАГРАМИ

## 8.1 Class Diagram

```
┌─────────────────────────┐
│       User              │
├─────────────────────────┤
│ - id: UUID              │
│ - email: String         │
│ - password_hash: String │
│ - role: String          │
├─────────────────────────┤
│ + register()            │
│ + login()               │
│ + uploadVideo()         │
│ + createRoom()          │
└─────────────────────────┘
           │
           │ 1:N
           ▼
┌─────────────────────────┐
│       Video             │
├─────────────────────────┤
│ - id: Integer           │
│ - uuid: UUID            │
│ - title: String         │
│ - storage_path: String  │
│ - status: String        │
│ - uploaded_by_id: UUID  │
├─────────────────────────┤
│ + upload()              │
│ + transcode()           │
│ + delete()              │
└─────────────────────────┘
           │
           │ 1:N
           ▼
┌─────────────────────────┐
│      Subtitle           │
├─────────────────────────┤
│ - id: UUID              │
│ - video_id: Integer     │
│ - language: String      │
│ - storage_path: String  │
├─────────────────────────┤
│ + upload()              │
│ + delete()              │
└─────────────────────────┘

┌─────────────────────────┐
│        Room             │
├─────────────────────────┤
│ - id: UUID              │
│ - video_id: Integer     │
│ - host_user_id: UUID    │
│ - is_live: Boolean      │
├─────────────────────────┤
│ + create()              │
│ + join()                │
│ + leave()               │
│ + broadcast()           │
└─────────────────────────┘
           │
           │ 1:N
           ▼
┌─────────────────────────┐
│     RoomMember          │
├─────────────────────────┤
│ - room_id: UUID         │
│ - user_id: UUID         │
│ - role: String          │
│ - joined_at: DateTime   │
├─────────────────────────┤
│ + kick()                │
└─────────────────────────┘
```

---

## 8.2 Sequence Diagram - Създаване на стая

```
User        Frontend       API          Channel       Database
 │              │            │             │              │
 │ Click        │            │             │              │
 │ "Create"     │            │             │              │
 ├─────────────>│            │             │              │
 │              │ POST       │             │              │
 │              │ /api/rooms │             │              │
 │              ├───────────>│             │              │
 │              │            │ INSERT      │              │
 │              │            │ room        │              │
 │              │            ├────────────────────────────>│
 │              │            │<────────────────────────────┤
 │              │            │             │              │
 │              │<───────────┤             │              │
 │              │ {room_id}  │             │              │
 │              │            │             │              │
 │              │ Connect    │             │              │
 │              │ WebSocket  │             │              │
 │              ├────────────────────────>│              │
 │              │            │             │              │
 │              │            │             │ INSERT       │
 │              │            │             │ room_member  │
 │              │            │             ├─────────────>│
 │              │            │             │<─────────────┤
 │              │            │             │              │
 │              │<────────────────────────┤              │
 │              │ {is_host: true}         │              │
 │              │            │             │              │
 │<─────────────┤            │             │              │
 │ Show room    │            │             │              │
 │              │            │             │              │
```

---

## 8.3 Sequence Diagram - Video Sync

```
User A      Player A    Channel A    Server    Channel B    Player B    User B
  │            │           │           │           │           │           │
  │ Click Play │           │           │           │           │           │
  ├───────────>│           │           │           │           │           │
  │            │ push      │           │           │           │           │
  │            │ "play"    │           │           │           │           │
  │            ├──────────>│           │           │           │           │
  │            │           │ broadcast │           │           │           │
  │            │           ├──────────>│           │           │           │
  │            │           │           │ "play"    │           │           │
  │            │           │           ├──────────>│           │           │
  │            │           │           │           │ play()    │           │
  │            │           │           │           ├──────────>│           │
  │            │           │           │           │           │ Video     │
  │            │           │           │           │           │ plays     │
  │            │           │           │           │           ├──────────>│
  │            │           │           │           │           │           │
```

---

## 8.4 Use Case Diagram

```
                    ┌──────────────────┐
                    │  WatchTogether   │
                    │     System       │
                    └──────────────────┘
                            │
        ┌───────────────────┼───────────────────┐
        │                   │                   │
   ┌────────┐         ┌──────────┐        ┌─────────┐
   │  User  │         │   Host   │        │  Admin  │
   └────────┘         └──────────┘        └─────────┘
        │                   │                   │
        │                   │                   │
   ┌────▼─────┐        ┌────▼─────┐       ┌────▼─────┐
   │ Register │        │ Create   │       │ Manage   │
   │  Login   │        │  Room    │       │  Users   │
   └──────────┘        └──────────┘       └──────────┘
        │                   │                   │
   ┌────▼─────┐        ┌────▼─────┐       ┌────▼─────┐
   │  Upload  │        │   Kick   │       │  Delete  │
   │  Video   │        │  Users   │       │  Videos  │
   └──────────┘        └──────────┘       └──────────┘
        │                   │
   ┌────▼─────┐        ┌────▼─────┐
   │   Join   │        │ Control  │
   │   Room   │        │ Playback │
   └──────────┘        └──────────┘
        │
   ┌────▼─────┐
   │  Upload  │
   │Subtitles │
   └──────────┘
```

\newpage

# 9. БЪДЕЩИ ПОДОБРЕНИЯ

## 9.1 Функционалности

### 9.1.1 Chat система

- Real-time чат в стаите
- Emoji поддръжка
- File sharing в чата

### 9.1.2 Video плейлист

- Множество видеа в една стая
- Автоматично преминаване към следващо
- Shuffle и repeat режими

### 9.1.3 Recording

- Запис на стая session
- Replay функционалност
- Export като видео файл

### 9.1.4 Screen sharing

- Споделяне на екран вместо видео
- Collaborative viewing на документи
- Presentation режим

---

## 9.2 Технически подобрения

### 9.2.1 CDN интеграция

- Cloudflare CDN за видео файлове
- Глобално разпределение
- Намаляване на latency

### 9.2.2 Video качество адаптация

- Автоматично избиране на качество спрямо bandwidth
- Smooth transitions между качества
- Manual quality selector

### 9.2.3 Mobile приложение

- iOS приложение (Swift)
- Android приложение (Kotlin)
- React Native алтернатива

### 9.2.4 Analytics

- Watch time статистики
- User engagement metrics
- Popular videos tracking

---

## 9.3 Scalability

### 9.3.1 Horizontal scaling

- Multiple Phoenix nodes
- Redis за shared state
- Load balancing

### 9.3.2 Database optimization

- Read replicas
- Partitioning на videos таблица
- Materialized views

### 9.3.3 Microservices

- Separate transcode service
- Separate auth service
- API Gateway

---

## 9.4 Архитектурни ограничения и планирани подобрения

### 9.4.1 Frontend: Миграция от Vanilla JavaScript

**Текущ проблем:**

Vanilla JavaScript подходът, въпреки образователните си предимства (виж Секция 1.5.2), създава значителни предизвикателства при скалиране на UI сложността:

**State management сложност:**
```javascript
// Текущо: Императивен код с множество side effects
let isPlaying = false;
let currentTime = 0;
let participants = [];

function updatePlayState(playing) {
  isPlaying = playing;
  updateUI();
  broadcastToChannel();
  logEvent();
}

function updateParticipants(newList) {
  participants = newList;
  renderParticipantList();
  updateOnlineCount();
}

// Проблем: State разпръснат в множество променливи
// Няма single source of truth
// Трудно debugging при race conditions
```

**Липса на реактивност:**
```javascript
// Ръчно updates на DOM при всяка промяна
function renderParticipantList() {
  const container = document.getElementById('participants');
  container.innerHTML = '';  // Inefficient: full re-render

  participants.forEach(p => {
    const el = document.createElement('div');
    el.textContent = p.name;
    container.appendChild(el);
  });
}
```

**Code duplication и spaghetti:**
```javascript
// Множество event listeners с дублирана логика
player.on('play', () => {
  updatePlayButton();
  sendPlayEvent();
  logPlayback();
});

player.on('pause', () => {
  updatePlayButton();
  sendPauseEvent();
  logPlayback();
});

// updatePlayButton() и logPlayback() се дублират
```

**Планирано решение - Миграция към Svelte:**

```svelte
<script>
  // Reactive declarations
  let isPlaying = false;
  let currentTime = 0;
  let participants = [];

  // Auto-computed value
  $: onlineCount = participants.length;

  // Reactive statement - executes when isPlaying changes
  $: if (isPlaying) {
    channel.push("playback_event", { event: "play", time: currentTime });
  }

  function handlePlay() {
    isPlaying = true;  // UI updates автоматично
  }
</script>

<!-- Declarative template с 2-way binding -->
<button on:click={handlePlay}>
  {isPlaying ? 'Pause' : 'Play'}
</button>

<div class="participants">
  {#each participants as participant}
    <div class="participant">{participant.name}</div>
  {/each}
</div>
```

**Предимства на Svelte:**
- **No virtual DOM**: Compile-time оптимизации (по-бързо от React)
- **Reactive by default**: `$:` декларации елиминират ръчни updates
- **Малък bundle**: 1.6KB runtime vs. React 42KB
- **Type safety**: TypeScript интеграция
- **Single source of truth**: Store API за глобален state

**Алтернатива - Vue 3 Composition API:**
```javascript
import { ref, computed, watch } from 'vue';

export default {
  setup() {
    const isPlaying = ref(false);
    const participants = ref([]);

    const onlineCount = computed(() => participants.value.length);

    watch(isPlaying, (newVal) => {
      if (newVal) {
        channel.push("playback_event", { event: "play" });
      }
    });

    return { isPlaying, participants, onlineCount };
  }
}
```

---

### 9.4.2 Storage: Миграция към Object Storage

**Текущ проблем:**

Локалното файлово съхранение (виж Секция 1.5.1) има критични ограничения за production environments:

**Липса на horizontal scaling:**
```
Current Architecture:
┌─────────────────┐
│  Phoenix Node   │
│  (Single VM)    │
│                 │
│  /priv/uploads/ │ ← Видеа на local disk
│    video1.mp4   │
│    video2.mp4   │
└─────────────────┘

Проблем: Не може да добавим втори Phoenix node
         Файловете са на един сървър
```

**Storage capacity limit:**
- Single disk capacity (например 500GB SSD)
- Няма автоматичен cleanup при недостиг на място
- Manual scaling изисква downtime

**Backup complexity:**
- Ръчни rsync/backup скриптове
- Няма versioning на файлове
- Single point of failure (disk failure = data loss)

**Network bottleneck:**
- Всички video requests минават през Phoenix VM
- Phoenix process memory pressure при множество concurrent streams
- Bandwidth лимитиран от network interface на сървъра

**Планирано решение - S3-compatible Object Storage:**

**Architecture:**
```
Production Architecture:
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│  Phoenix Node 1 │     │  Phoenix Node 2 │     │  Phoenix Node 3 │
│                 │     │                 │     │                 │
│  (Stateless)    │     │  (Stateless)    │     │  (Stateless)    │
└────────┬────────┘     └────────┬────────┘     └────────┬────────┘
         │                       │                       │
         └───────────────────────┼───────────────────────┘
                                 │
                    ┌────────────▼────────────┐
                    │   S3 / MinIO / Wasabi   │
                    │   Object Storage        │
                    │                         │
                    │  - Unlimited capacity   │
                    │  - Versioning           │
                    │  - Lifecycle policies   │
                    │  - CDN integration      │
                    └─────────────────────────┘
```

**Implementation план:**

```elixir
# 1. Add ExAws dependency
defp deps do
  [
    {:ex_aws, "~> 2.5"},
    {:ex_aws_s3, "~> 2.4"},
    {:sweet_xml, "~> 0.7"}  # For S3 XML parsing
  ]
end

# 2. Configuration
config :ex_aws,
  access_key_id: System.get_env("AWS_ACCESS_KEY_ID"),
  secret_access_key: System.get_env("AWS_SECRET_ACCESS_KEY"),
  region: "eu-central-1"

config :watch_together, :storage,
  adapter: WatchTogether.Storage.S3Adapter,  # Switchable
  bucket: "watch-together-videos"

# 3. Storage adapter protocol
defprotocol WatchTogether.Storage.Adapter do
  def upload(adapter, file_path, key)
  def download_url(adapter, key, expires_in)
  def delete(adapter, key)
end

# 4. S3 implementation
defmodule WatchTogether.Storage.S3Adapter do
  alias ExAws.S3

  def upload(file_path, key) do
    file_path
    |> S3.Upload.stream_file()
    |> S3.upload(bucket(), key)
    |> ExAws.request()
  end

  def download_url(key, expires_in \\ 3600) do
    # Presigned URL - CDN cacheable
    S3.presigned_url(:get, bucket(), key, expires_in: expires_in)
  end

  def delete(key) do
    S3.delete_object(bucket(), key)
    |> ExAws.request()
  end

  defp bucket, do: Application.get_env(:watch_together, :storage)[:bucket]
end

# 5. Migration strategy
defmodule WatchTogether.Storage.Migrator do
  # Migrate existing files to S3
  def migrate_to_s3 do
    Videos.list_all_videos()
    |> Enum.each(fn video ->
      with {:ok, _} <- S3Adapter.upload(video.storage_path, video.uuid),
           {:ok, _} <- Videos.update_video(video, %{storage_type: "s3"}) do
        File.rm(video.storage_path)  # Cleanup local
      end
    end)
  end
end
```

**Предимства:**
- ✅ **Horizontal scaling**: Всеки Phoenix node може да upload/download
- ✅ **Unlimited capacity**: S3 няма практичен лимит
- ✅ **Durability**: 99.999999999% (11 девети) durability
- ✅ **CDN integration**: CloudFront/CloudFlare за global distribution
- ✅ **Lifecycle policies**: Автоматичен cleanup на стари файлове
- ✅ **Versioning**: Защита срещу accidental deletion

**Cost:**
- S3: ~$0.023/GB/month (Standard tier)
- Wasabi: $5.99/TB/month (по-евтино за large files)
- MinIO: Self-hosted S3-compatible (безплатно, но infrastructure cost)

---

### 9.4.3 Transcoding: Separate Worker Service

**Текущ проблем:**

Транскодирането на същия Phoenix сървър (виж Секция 1.5.3) има performance implications:

**CPU pressure:**
```elixir
# FFmpeg transcode консумира 100% на 4 CPU cores
defmodule WatchTogether.Transcoder do
  def transcode_to_hls(input_path) do
    System.cmd("ffmpeg", [
      "-i", input_path,
      "-c:v", "libx264",
      "-crf", "23",
      "-preset", "medium",  # CPU intensive!
      "-threads", "4",      # Заема 4 cores
      ...
    ])
  end
end
```

**Impact на user-facing операции:**
- WebSocket latency скача от 10ms на 50-100ms при активен transcode
- API response time се увеличава (database queries забавени от CPU contention)
- BEAM scheduler pressure (въпреки preemptive multitasking)

**Horizontal scaling проблем:**
```
Current:
┌─────────────────────────┐
│  Phoenix + Transcode    │
│                         │
│  WebSocket │ Oban       │ ← CPU bound операции
│  Channels  │ Transcode  │   засягат WebSockets
└─────────────────────────┘

Проблем: Не може да scale WebSocket capacity независимо от transcode capacity
```

**Планирано решение - Microservice Architecture:**

```
Production Architecture:
┌─────────────────────────┐         ┌─────────────────────────┐
│  Phoenix Cluster        │         │  Transcode Workers      │
│  (User-facing)          │         │  (CPU-intensive)        │
│                         │         │                         │
│  - WebSocket Channels   │         │  - FFmpeg transcode     │
│  - API endpoints        │         │  - Oban queue: transcode│
│  - Authentication       │         │  - Auto-scaling (K8s)   │
│                         │         │                         │
│  CPU: Low (10-20%)      │         │  CPU: High (80-100%)    │
│  Scale: By connections  │         │  Scale: By queue depth  │
└────────┬────────────────┘         └────────┬────────────────┘
         │                                   │
         └────────────┬──────────────────────┘
                      │
         ┌────────────▼────────────┐
         │  PostgreSQL + Redis     │
         │  Shared state           │
         └─────────────────────────┘
```

**Implementation:**

```elixir
# 1. Phoenix cluster - Remove transcode workers
config :watch_together, Oban,
  queues: [
    default: 10,
    # transcode: 0  <- Disable transcode queue on Phoenix nodes
  ]

# 2. Separate transcode service (can be different VM/container)
# transcode_worker/config/config.exs
config :transcode_worker, Oban,
  repo: WatchTogether.Repo,
  queues: [
    transcode: 10  # Only process transcode jobs
  ]

# 3. Communication via database (Oban jobs table)
# Phoenix enqueues job:
defmodule WatchTogetherWeb.VideoController do
  def upload(conn, %{"file" => file}) do
    with {:ok, video} <- Videos.create_video(attrs),
         {:ok, _job} <- TranscodeWorker.new(%{video_id: video.id})
                        |> Oban.insert() do
      # Job queued, worker picks it up
      json(conn, %{status: "processing"})
    end
  end
end

# 4. Auto-scaling (Kubernetes HPA)
# transcode-worker-deployment.yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: transcode-worker
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: transcode-worker
  minReplicas: 2
  maxReplicas: 20
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 80
  # Scale up when CPU > 80% across workers
```

**Alternative: Serverless transcode (AWS Lambda):**
```elixir
defmodule WatchTogether.Transcoder.LambdaAdapter do
  # Invoke AWS Lambda function for transcode
  def transcode_async(video_id) do
    ExAws.Lambda.invoke("transcode-video-function", %{
      video_id: video_id,
      callback_url: "#{base_url()}/api/transcode/callback"
    })
    |> ExAws.request()
  end
end

# Lambda scales automatically, pay per execution
# Cost: $0.20 per 1GB-second
```

**Предимства:**
- ✅ **Isolation**: CPU-intensive операции не засягат user experience
- ✅ **Independent scaling**: Scale Phoenix за connections, workers за transcode
- ✅ **Cost optimization**: Transcode workers могат да бъдат spot instances (70% по-евтино)
- ✅ **Fault tolerance**: Crash на transcode worker не crash-ва Phoenix
- ✅ **Flexibility**: Various transcode strategies (serverless, dedicated, GPU instances)

**Migration стратегия:**
1. **Phase 1**: Отделен transcode container на същия host (Docker Compose)
2. **Phase 2**: Kubernetes deployment с auto-scaling
3. **Phase 3**: Serverless (Lambda/Cloud Run) за variable workloads

\newpage

# 10. TROUBLESHOOTING

## 10.1 Чести проблеми

### 10.1.1 Видеото не се възпроизвежда

**Симптоми:** Черен екран, no video loads

**Решения:**
1. Проверете browser console за грешки
2. Verify video file format (трябва да е MP4)
3. Check network tab - дали manifest.m3u8 се зарежда
4. Проверете FFmpeg logs за transcode грешки

### 10.1.2 Субтитрите не се показват

**Симптоми:** Subtitle track се вижда но не се показва текст

**Решения:**
1. Verify .vtt file format
2. Check character encoding (UTF-8)
3. Inspect browser console за CORS грешки
4. Validate WebVTT syntax

**Правилен WebVTT формат:**
```
WEBVTT

00:00:01.000 --> 00:00:04.000
Text here
```

### 10.1.3 WebSocket disconnection

**Симптоми:** Events не се синхронизират

**Решения:**
1. Check network connectivity
2. Verify WebSocket connection в Network tab
3. Check Phoenix logs за errors
4. Restart Phoenix server

### 10.1.4 Database connection errors

**Симптоми:** Can't connect to database

**Решения:**
1. Verify PostgreSQL е running
2. Check credentials в config
3. Test connection: `psql -U postgres -d watch_together_dev`
4. Check PostgreSQL logs

---

## 10.2 Log файлове

### 10.2.1 Phoenix logs

**Location:** `_build/dev/lib/watch_together/priv/log/`

**Viewing:**
```bash
tail -f _build/dev/lib/watch_together/priv/log/dev.log
```

### 10.2.2 FFmpeg logs

**Location:** `/tmp/ffmpeg_*.log`

**Viewing:**
```bash
tail -f /tmp/ffmpeg_transcode.log
```

### 10.2.3 PostgreSQL logs

**Ubuntu:** `/var/log/postgresql/postgresql-14-main.log`

**Viewing:**
```bash
sudo tail -f /var/log/postgresql/postgresql-14-main.log
```

---

## 10.3 Performance issues

### 10.3.1 Slow video loading

**Diagnosis:**
```bash
# Check disk I/O
iostat -x 1

# Check network bandwidth
iftop
```

**Solutions:**
- Use SSD за video storage
- Enable CDN
- Reduce video bitrate

### 10.3.2 High CPU usage

**Diagnosis:**
```bash
# Check process CPU
top -p $(pgrep beam.smp)

# Check FFmpeg processes
ps aux | grep ffmpeg
```

**Solutions:**
- Limit concurrent transcode jobs
- Use lower FFmpeg preset (faster)
- Add more CPU cores

### 10.3.3 Memory leaks

**Diagnosis:**
```bash
# Monitor Erlang memory
:observer.start()
```

**Solutions:**
- Restart Phoenix periodically
- Fix memory leaks в кода
- Increase swap space

\newpage

# 11. ЗАКЛЮЧЕНИЕ

## 11.1 Резюме

WatchTogether е пълнофункционална платформа за синхронизирано гледане на видео съдържание, изградена с модерни технологии. Системата предлага:

- **Надеждна архитектура** базирана на Elixir и Phoenix
- **Real-time синхронизация** чрез WebSocket
- **Scalable design** готов за хоризонтално мащабиране
- **User-friendly интерфейс** с Plyr video player
- **Гъвкаво съхранение** - локално и Google Drive

## 11.2 Ключови постижения

1. **Пълна real-time синхронизация** между множество потребители
2. **HLS транскодиране** за адаптивно качество
3. **Субтитри поддръжка** на множество езици
4. **Robust аутентикация** с JWT tokens
5. **Production-ready** код и архитектура

## 11.3 Технологични решения

Използвани са industry-standard решения:
- **Elixir/Phoenix** за concurrency и fault tolerance
- **PostgreSQL** за надеждно data storage
- **WebSocket** за low-latency комуникация
- **FFmpeg** за professional video processing
- **HLS** за adaptive streaming

## 11.4 Препоръки за production

При deployment в production препоръчваме:

1. **Load balancing** с nginx или HAProxy
2. **Database replication** за high availability
3. **CDN интеграция** за global distribution
4. **Monitoring** с Prometheus и Grafana
5. **Backup стратегия** за videos и database
6. **SSL/TLS** за всички connections
7. **Rate limiting** за API endpoints
8. **Log aggregation** с ELK stack

## 11.5 Поддръжка

За въпроси и support:
- **Email:** support@watchtogether.com
- **Documentation:** https://docs.watchtogether.com
- **GitHub Issues:** https://github.com/your-repo/watch-together/issues

---

**Край на документация**

---

**Версия:** 1.0
**Дата:** Януари 2026
**Автор:** WatchTogether Development Team

---

# APPENDIX

## A. Glossary (Речник на термините)

- **HLS** - HTTP Live Streaming, adaptive streaming protocol
- **WebSocket** - Bidirectional communication protocol
- **JWT** - JSON Web Token, authentication token format
- **Bcrypt** - Password hashing algorithm
- **CORS** - Cross-Origin Resource Sharing
- **CDN** - Content Delivery Network
- **Transcode** - Convert video from one format to another
- **Manifest** - HLS playlist file (.m3u8)
- **Channel** - Phoenix real-time communication channel
- **Context** - Phoenix business logic boundary

## B. Използвани команди

### Mix commands
```bash
mix deps.get              # Install dependencies
mix ecto.create           # Create database
mix ecto.migrate          # Run migrations
mix phx.server            # Start server
mix test                  # Run tests
mix release               # Build release
```

### Database commands
```bash
psql -U postgres                    # Connect to PostgreSQL
createdb watch_together_dev         # Create database
pg_dump watch_together_dev > backup.sql  # Backup
psql watch_together_dev < backup.sql     # Restore
```

### FFmpeg commands
```bash
# Check video info
ffprobe -v error -show_format -show_streams video.mp4

# Convert to HLS
ffmpeg -i input.mp4 -codec copy -start_number 0 -hls_time 10 -hls_list_size 0 -f hls output.m3u8
```

## C. Environment Variables

```bash
# Database
DATABASE_URL=postgresql://user:pass@host:5432/db
PGUSER=postgres
PGPASSWORD=password
PGHOST=localhost
PGPORT=5432
PGDATABASE=watch_together_dev

# Phoenix
SECRET_KEY_BASE=your-secret-key
PHX_HOST=localhost
PHX_SERVER=true
PORT=4000

# Storage
UPLOAD_PATH=/var/uploads
MAX_UPLOAD_SIZE=5368709120  # 5GB

# FFmpeg
FFMPEG_PATH=/usr/bin/ffmpeg
FFPROBE_PATH=/usr/bin/ffprobe

# Google Drive (optional)
GOOGLE_DRIVE_API_KEY=your-api-key
```

## D. SQL Schema Reference

Пълна SQL схема е налична в:
`priv/repo/structure.sql`

Generate schema:
```bash
mix ecto.dump
```

\newpage

## E. Контакти и ресурси

### Официални линкове
- **Уебсайт:** https://watchtogether.com
- **GitHub:** https://github.com/your-org/watch-together
- **Documentation:** https://docs.watchtogether.com

### Технологии документация
- **Phoenix:** https://hexdocs.pm/phoenix
- **Ecto:** https://hexdocs.pm/ecto
- **Plyr.js:** https://plyr.io
- **HLS.js:** https://github.com/video-dev/hls.js

### Community
- **Elixir Forum:** https://elixirforum.com
- **Phoenix Discord:** https://discord.gg/elixir
- **Stack Overflow:** Tag [elixir] [phoenix-framework]

---

**Благодарим че използвате WatchTogether!**
