# WatchTogether

**A real-time, multi-user video watching platform built with Elixir/Phoenix, WebSockets, PostgreSQL, FFmpeg, and HLS streaming.**

WatchTogether lets users upload videos, create private rooms, and watch content together with synchronized playback. It supports local video storage as well as optional Google Drive sources, subtitles, user authentication, and host-controlled room management.

## Features

* **Real-time synchronization** — play, pause, and seek events are synchronized through Phoenix Channels and WebSockets.
* **Multi-user rooms** — multiple participants can watch the same video in a shared room.
* **Video uploads** — users can upload MP4 videos for processing.
* **Google Drive integration** — optionally stream videos from shared Google Drive sources without storing them on the application server.
* **HLS transcoding** — uploaded videos are processed with FFmpeg into adaptive HLS streams.
* **Multiple quality levels** — generated streams can include 1080p, 720p, 480p, and 360p variants.
* **Subtitles** — supports user-uploaded WebVTT subtitle files and multiple languages.
* **Room permissions** — hosts can manage participants and remove users from a room.
* **JWT authentication** — protected API endpoints use bearer-token authentication.
* **Self-hosted** — designed to run on your own infrastructure for greater control over data and storage.
* **Cloudflare Tunnel support** — local development can be exposed publicly without traditional port forwarding.

## Architecture

```text
                    ┌──────────────────────────────┐
                    │          Frontend            │
                    │  Vanilla JS + Vite + Plyr   │
                    │            HLS.js             │
                    └──────────────┬───────────────┘
                                   │
                            HTTP / WebSocket
                                   │
                    ┌──────────────▼───────────────┐
                    │        Phoenix / Elixir       │
                    ├──────────────────────────────┤
                    │ REST API                      │
                    │ Phoenix Channels              │
                    │ JWT Authentication            │
                    │ Users / Videos / Rooms        │
                    │ Subtitles / Permissions       │
                    └───────┬───────────┬──────────┘
                            │           │
                 ┌──────────▼───┐   ┌──▼──────────────┐
                 │ PostgreSQL   │   │ Background Jobs │
                 │              │   │     Oban        │
                 └──────────────┘   └──────┬──────────┘
                                            │
                                       ┌────▼─────┐
                                       │  FFmpeg  │
                                       │ HLS      │
                                       │ Transcode│
                                       └──────────┘

                         Video Storage
                   ┌───────────────────────┐
                   │ Local Files / Drive   │
                   └───────────────────────┘
```

## Technology Stack

| Component                 | Technology                      |
| ------------------------- | ------------------------------- |
| Backend                   | Elixir                          |
| Web Framework             | Phoenix                         |
| Database                  | PostgreSQL                      |
| Real-time                 | Phoenix Channels / WebSocket    |
| Background Jobs           | Oban                            |
| Video Processing          | FFmpeg / FFprobe                |
| Streaming                 | HLS                             |
| Frontend                  | Vanilla JavaScript / ES6+       |
| Frontend Tooling          | Vite                            |
| Video Player              | Plyr.js                         |
| HLS Playback              | HLS.js                          |
| Authentication            | JWT                             |
| Password Hashing          | Bcrypt                          |
| Public Development Access | Cloudflare Tunnel               |
| Storage                   | Local filesystem / Google Drive |

## How it works

### 1. Video upload

The user uploads an MP4 file through the frontend.

```text
User
  ↓
POST /api/videos
  ↓
Phoenix
  ↓
Store metadata in PostgreSQL
  ↓
Store source video
  ↓
Create Oban transcode job
```

The API responds without waiting for the entire video to be transcoded.

### 2. Background transcoding

Oban schedules a background job for the video.

```text
Oban
  ↓
TranscodeWorker
  ↓
FFmpeg
  ↓
HLS playlists + segments
  ↓
Video status = ready
```

The system can generate multiple quality levels:

```text
1080p
720p
480p
360p
```

This allows the player to select an appropriate stream based on available bandwidth.

### 3. Creating a room

Once a video is ready, a user can create a room.

```text
POST /api/rooms
        ↓
Room created
        ↓
Host assigned
        ↓
Phoenix Channel created
        ↓
Participants can join
```

Room IDs use UUIDs, and rooms maintain their own participant state.

### 4. Real-time synchronization

Participants connect to:

```text
room:<ROOM_ID>
```

Playback events are broadcast through Phoenix Channels.

Example:

```text
User A
  │
  │ play @ 123.45s
  ▼
Phoenix Channel
  │
  ├──────────────► User B
  ├──────────────► User C
  └──────────────► User D
```

Supported synchronization events include:

* `play`
* `pause`
* `seek`
* `user_joined`
* `user_left`
* `user_kicked`

The frontend also prevents event loops when receiving synchronized playback events.

## Backend architecture

The Phoenix backend is organized around application contexts.

### Authentication

`WatchTogether.Auth`

* user registration;
* login/logout;
* JWT generation;
* password hashing;
* current-user lookup.

### Videos

`WatchTogether.Videos`

* upload management;
* metadata;
* local / Google Drive storage;
* transcoding job scheduling;
* video status tracking.

### Rooms

`WatchTogether.Rooms`

* room creation;
* room lookup;
* participant management;
* host permissions.

### Subtitles

`WatchTogether.Subtitles`

* WebVTT uploads;
* format validation;
* language metadata;
* subtitle management.

### Real-time layer

`RoomChannel`

Handles:

* participant join/leave;
* playback synchronization;
* room presence;
* host actions;
* user removal.

## Database

PostgreSQL stores application state and metadata.

Main entities include:

```text
users
videos
subtitles
rooms
room_members
transcodes
```

The `videos` table stores information such as:

* video UUID;
* title;
* storage path;
* HLS manifest path;
* MIME type;
* duration;
* size;
* upload owner;
* processing status;
* checksum;
* metadata;
* storage type;
* optional Google Drive URL.

Rooms are associated with videos and hosts, while `room_members` tracks participants and roles.

## API

Protected endpoints use:

```http
Authorization: Bearer <jwt_token>
```

### Authentication

```http
POST /api/auth/register
POST /api/auth/login
POST /api/auth/logout
GET  /api/auth/me
```

### Videos

```http
GET    /api/videos
GET    /api/videos/:id
POST   /api/videos
DELETE /api/videos/:id
```

### Rooms

```http
POST /api/rooms
GET  /api/rooms/:id
GET  /api/rooms/:room_id/members
```

### Subtitles

```http
GET    /api/videos/:video_id/subtitles
POST   /api/videos/:video_id/subtitles
DELETE /api/subtitles/:id
```

## Real-time events

The main WebSocket channel is:

```text
room:<ROOM_ID>
```

### Play

```javascript
channel.push("play", {time: 123.45});
```

Broadcast:

```javascript
channel.on("play", (payload) => {
  player.currentTime = payload.time;
  player.play();
});
```

### Pause

```javascript
channel.push("pause", {time: 123.45});
```

### Seek

```javascript
channel.push("seek", {time: 200.0});
```

### Participant events

```text
user_joined
user_left
user_kicked
```

### Host controls

The room host can remove a participant:

```javascript
channel.push("kick_user", {
  user_id: "target-user-uuid"
});
```

## Authentication and security

The application uses JWT-based authentication for protected API operations.

Passwords are stored using Bcrypt hashing rather than plaintext values.

Room-level authorization is applied to host-only operations such as participant removal.

The application also validates video and subtitle uploads before processing them.

For videos, invalid formats and oversized uploads are rejected before entering the processing pipeline. WebVTT subtitle files are validated before they are stored.

## Storage

WatchTogether supports two storage modes:

### Local storage

Uploaded videos are stored on the application server.

This is useful for:

* self-hosted deployments;
* local development;
* educational environments;
* controlled private infrastructure.

### Google Drive

A Google Drive source can be associated with a video so the application can use an externally hosted source rather than storing another copy locally.

The system tracks the storage type in the database.

## Why Elixir/Phoenix?

The project was built specifically to explore functional programming and the BEAM ecosystem.

Phoenix provides a strong fit for real-time applications because the platform naturally supports large numbers of lightweight concurrent processes.

The project uses several BEAM-oriented concepts:

* pattern matching;
* immutable data;
* functional pipelines;
* message passing;
* GenServer-based state management;
* process isolation;
* supervision and fault tolerance.

For example, room presence can be maintained through a GenServer rather than shared mutable state.

```elixir
defmodule WatchTogether.RoomPresence do
  use GenServer

  def handle_cast({:user_joined, room_id, user_id}, state) do
    new_state =
      Map.update(
        state,
        room_id,
        [user_id],
        &[user_id | &1]
      )

    broadcast_presence_update(
      room_id,
      new_state[room_id]
    )

    {:noreply, new_state}
  end
end
```

## Background processing

Video transcoding is handled asynchronously using Oban.

```elixir
defmodule WatchTogether.Workers.TranscodeWorker do
  use Oban.Worker,
    queue: :transcode,
    max_attempts: 3

  @impl Oban.Worker
  def perform(%Oban.Job{
        args: %{"video_id" => video_id}
      }) do

    video = Videos.get_video!(video_id)

    result =
      Transcoder.transcode_to_hls(
        video.storage_path
      )

    case result do
      {:ok, manifest_path} ->
        Videos.update_video(
          video,
          %{
            status: "ready",
            manifest_path: manifest_path
          }
        )

        :ok

      {:error, reason} ->
        {:error, reason}
    end
  end
end
```

This separates the upload request from the CPU-intensive transcoding operation and gives the application retry behavior for failed jobs.

## Performance considerations

The current architecture intentionally keeps transcoding on the same machine as Phoenix for simplicity and to demonstrate BEAM process isolation.

This is suitable for development and educational deployments, but it creates a known production constraint:

```text
Phoenix
 ├── WebSocket connections
 ├── REST API
 └── Oban
       └── FFmpeg transcoding
```

FFmpeg is CPU-intensive and can compete for host resources with user-facing operations.

The project therefore identifies separating transcoding into independent workers as a future architectural step.

A production-oriented architecture could become:

```text
                  ┌───────────────┐
                  │ Phoenix Nodes │
                  │ API + WS      │
                  └───────┬───────┘
                          │
                       Job Queue
                          │
             ┌────────────▼────────────┐
             │   Transcoding Workers   │
             │        FFmpeg           │
             └─────────────────────────┘
```

This would allow the application layer and video-processing layer to scale independently.

## Scalability roadmap

The current implementation is designed to evolve from a single-host deployment toward a distributed architecture.

Possible next steps include:

### Storage

Move from local filesystem storage to an S3-compatible adapter.

```text
Phoenix
   ↓
Storage Adapter
   ├── Local
   └── S3-compatible storage
```

### Background processing

Move transcoding into dedicated workers.

```text
Phoenix
   ↓
Oban / Job Queue
   ↓
Transcode Workers
```

### Infrastructure

A future production deployment could use:

* Nginx or HAProxy for load balancing;
* PostgreSQL replication;
* CDN delivery;
* monitoring with Prometheus and Grafana;
* centralized logging;
* backups;
* SSL/TLS;
* API rate limiting.

## Local development

### Requirements

* Elixir 1.14+
* Erlang/OTP 25+
* PostgreSQL 14+
* Node.js 18+
* npm 8+
* FFmpeg 4.4+

Recommended hardware:

* 4+ CPU cores
* 8+ GB RAM
* SSD storage
* 100 Mbps network connection

## Installation

Clone the repository:

```bash
git clone https://github.com/Frantoma0/watch-together.git
cd watch-together
```

Install Elixir dependencies:

```bash
mix deps.get
mix deps.compile
```

Create your local database configuration in:

```text
config/dev.secret.exs
```

Example:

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

Generate a secret key:

```bash
mix phx.gen.secret
```

Create and migrate the database:

```bash
mix ecto.create
mix ecto.migrate
```

Install frontend dependencies:

```bash
cd frontend
npm install
cd ..
```

Start Phoenix:

```bash
mix phx.server
```

The application is then available at:

```text
Frontend: http://localhost:5173
Backend API: http://localhost:4000
```

## Cloudflare Tunnel

For development or demonstrations, the local frontend can be exposed through Cloudflare Tunnel.

```bash
cloudflared tunnel --url http://localhost:5173
```

This is useful for:

* remote demonstrations;
* testing with multiple devices;
* sharing the application without port forwarding.

Quick tunnels generate temporary URLs and are intended for development rather than production.

Phoenix Channels/WebSockets can operate through the tunnel.

## Environment variables

Example configuration:

```env
DATABASE_URL=postgresql://user:pass@host:5432/db

PGUSER=postgres
PGPASSWORD=password
PGHOST=localhost
PGPORT=5432
PGDATABASE=watch_together_dev

SECRET_KEY_BASE=your-secret-key
PHX_HOST=localhost
PHX_SERVER=true
PORT=4000

UPLOAD_PATH=/var/uploads
MAX_UPLOAD_SIZE=5368709120

FFMPEG_PATH=/usr/bin/ffmpeg
FFPROBE_PATH=/usr/bin/ffprobe

GOOGLE_DRIVE_API_KEY=your-api-key
```

## Testing

Run the Elixir test suite with:

```bash
mix test
```

Useful project commands:

```bash
mix deps.get
mix ecto.create
mix ecto.migrate
mix phx.server
mix test
mix release
```

## Project structure

```text
watch-together/
├── config/
├── lib/
│   └── watch_together/
│       ├── auth/
│       ├── videos/
│       ├── rooms/
│       ├── subtitles/
│       ├── storage/
│       ├── workers/
│       └── ...
│
├── lib/
│   └── watch_together_web/
│       ├── controllers/
│       ├── channels/
│       ├── endpoint.ex
│       └── ...
│
├── frontend/
│   ├── src/
│   ├── index.html
│   └── ...
│
├── priv/
│   ├── repo/
│   └── static/
│
├── test/
├── mix.exs
└── README.md
```

## Project highlights

The project demonstrates several areas of software engineering in one system:

```text
Real-time systems
       +
Functional programming
       +
Concurrency
       +
Video processing
       +
Background jobs
       +
REST APIs
       +
WebSockets
       +
Database design
       +
Authentication
       +
Streaming
       +
Infrastructure planning
```

Rather than relying on a frontend framework abstraction, the client communicates directly with Phoenix Channels and the WebSocket layer. This makes the real-time protocol explicit and keeps the frontend lightweight.

On the backend, Elixir processes and Oban jobs provide isolation between user-facing operations and background workloads.

## Current limitations

The current version is primarily a learning and engineering project.

Known limitations include:

* local filesystem storage is not suitable for distributed deployment;
* transcoding still runs on the same host as Phoenix;
* large-scale horizontal deployment requires separate worker infrastructure;
* production deployments need additional monitoring, load balancing and backup infrastructure;
* Cloudflare Quick Tunnels are intended for development rather than production.

These limitations are documented as part of the project's architecture and roadmap.

## Future improvements

Planned architectural directions include:

* dedicated transcoding workers;
* S3-compatible object storage;
* independent worker scaling;
* Kubernetes deployment;
* CDN integration;
* improved monitoring and observability;
* stronger rate limiting;
* database replication;
* automated backups;
* enterprise authentication integrations.

## Academic Context

WatchTogether was developed as a fourth-year bachelor's course project for the **Functional Programming Languages** course at the Technical University of Varna.

The project focuses on applying functional programming concepts and the Elixir/Phoenix ecosystem to a real-time, multi-user application.

## License

MIT


