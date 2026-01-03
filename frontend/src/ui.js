// frontend/src/ui.js
import * as api from './api.js';
import { initializePlayer } from './player.js';

// Взимаме референции към всички елементи, които ще управляваме
const homeScreen = document.getElementById('home-screen');
const watchScreen = document.getElementById('watch-screen');
const videoList = document.getElementById('video-list');
const roomTitle = document.getElementById('room-title');
const player = document.getElementById('player');
const shareLinkContainer = document.getElementById('share-link-container');
const participantsList = document.getElementById('participants-list');

export function showHomeScreen() {
  watchScreen.style.display = 'none';
  homeScreen.style.display = 'block';
}

export async function showWatchScreen({ id, title, storage_path, manifest_path, status, storage_type, google_drive_url }) {
  homeScreen.style.display = 'none';
  watchScreen.style.display = 'block';
  roomTitle.innerText = `Now Watching: ${title}`;

  // Get player elements
  const videoPlayer = document.getElementById('player');
  const gdrivePlayer = document.getElementById('gdrive-player');
  const gdriveNotice = document.getElementById('gdrive-notice');

  // Clear existing subtitle tracks
  const existingTracks = videoPlayer.querySelectorAll('track');
  existingTracks.forEach(track => track.remove());

  // Check if it's a Google Drive video
  if (storage_type === 'google_drive' && google_drive_url) {
    // Show Google Drive iframe, hide video element
    videoPlayer.style.display = 'none';
    gdrivePlayer.style.display = 'block';
    gdriveNotice.style.display = 'block';
    gdrivePlayer.src = google_drive_url;
    console.log('Using Google Drive video in iframe:', google_drive_url);
    return; // Skip subtitle loading and player initialization
  } else {
    // Show video element, hide Google Drive iframe
    videoPlayer.style.display = 'block';
    gdrivePlayer.style.display = 'none';
    gdriveNotice.style.display = 'none';
    gdrivePlayer.src = '';
  }

  // Determine which video source to use for local/HLS videos
  let videoUrl;
  if (status === 'ready' && manifest_path) {
    // Use HLS manifest - relative URL works through Vite proxy for all users!
    videoUrl = manifest_path;
    console.log('Using HLS stream:', videoUrl);
  } else {
    // Fall back to original video - relative URL works through Vite proxy!
    videoUrl = storage_path;
    console.log('Using original video:', videoUrl);
    if (status === 'transcoding') {
      console.warn('Video is still transcoding, using original');
    }
  }

  // Initialize player with HLS support
  initializePlayer(player, videoUrl);

  // Load and add subtitles
  try {
    const subtitlesResponse = await api.getSubtitles(id);
    const subtitles = subtitlesResponse.data;

    subtitles.forEach((subtitle, index) => {
      const track = document.createElement('track');
      track.kind = 'subtitles';
      track.label = subtitle.label;
      track.srclang = subtitle.language;
      track.src = subtitle.storage_path; // Relative URL - works through Vite proxy!

      // Set first subtitle as default
      if (index === 0) {
        track.default = true;
      }

      player.appendChild(track);
    });
  } catch (error) {
    console.warn('Could not load subtitles:', error);
  }
}

export function displayShareLink(roomId, video) {
    const url = new URL(window.location.href);
    url.searchParams.set('roomId', roomId);
    // Добавяме и инфо за видеото, за да може "гостът" да го зареди
    url.searchParams.set('videoTitle', video.title);
    url.searchParams.set('videoPath', video.storage_path);

    shareLinkContainer.innerHTML = `
        <strong>Share this room</strong>
        <input type="text" class="share-input" value="${url.href}" readonly onclick="this.select()">
    `;
}

export function updateVideoList(videos) {
  videoList.innerHTML = '';

  if (videos.length === 0) {
    videoList.innerHTML = '<li class="text-center" style="grid-column: 1/-1; padding: 3rem;"><p>No videos yet. Upload one to get started!</p></li>';
    return;
  }

  videos.forEach(video => {
    const li = document.createElement('li');
    li.className = 'video-card';

    const createButton = document.createElement('button');
    createButton.innerText = 'Create Room';
    createButton.dataset.videoId = video.id;

    const subtitleButton = document.createElement('button');
    subtitleButton.innerText = 'Add Subtitle';
    subtitleButton.dataset.videoId = video.id;
    subtitleButton.className = 'button-secondary';

    // Create thumbnail HTML with fallback to gradient or Google Drive icon
    let thumbnailHTML = '';
    if (video.thumbnail_path) {
      thumbnailHTML = `<img src="${video.thumbnail_path}" alt="${video.title}" class="video-thumbnail-img" onerror="this.style.display='none'; this.parentElement.classList.add('no-thumbnail');">`;
    } else if (video.storage_type === 'google_drive') {
      thumbnailHTML = `<div class="gdrive-thumbnail-placeholder">☁️<br><span style="font-size: 0.8rem;">Google Drive</span></div>`;
    }

    // Create delete button
    const deleteButton = document.createElement('button');
    deleteButton.innerHTML = `
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <polyline points="3 6 5 6 21 6"></polyline>
        <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"></path>
        <line x1="10" y1="11" x2="10" y2="17"></line>
        <line x1="14" y1="11" x2="14" y2="17"></line>
      </svg>
    `;
    deleteButton.className = 'delete-video-btn';
    deleteButton.title = 'Delete video';
    deleteButton.dataset.videoId = video.id;
    deleteButton.dataset.videoTitle = video.title;

    // Create card HTML
    li.innerHTML = `
      <div class="video-thumbnail ${video.thumbnail_path ? '' : 'no-thumbnail'}">
        ${thumbnailHTML}
      </div>
      <div class="video-info">
        <div class="video-title">${video.title}</div>
        <div class="video-status">Status: ${video.status}</div>
        <div class="video-actions"></div>
      </div>
    `;

    // Add delete button to thumbnail area
    const thumbnailContainer = li.querySelector('.video-thumbnail');
    thumbnailContainer.appendChild(deleteButton);

    // Add buttons to actions container
    const actionsContainer = li.querySelector('.video-actions');
    actionsContainer.appendChild(createButton);
    actionsContainer.appendChild(subtitleButton);

    videoList.appendChild(li);
  });
}

export function updateParticipantList(members, isHost, currentUserId, kickCallback) {
  if (!participantsList) return;

  participantsList.innerHTML = '';

  if (members.length === 0) {
    participantsList.innerHTML = '<li class="participant-item text-center">No participants yet</li>';
    return;
  }

  members.forEach(member => {
    const li = document.createElement('li');
    li.className = 'participant-item';

    let displayName = member.email;

    // Mark current user
    if (member.user_id === currentUserId) {
      displayName += ' (You)';
    }

    // Create name with badges
    let nameHTML = `<span class="participant-name">${displayName}`;

    // Add host badge
    if (member.role === 'host') {
      nameHTML += ' <span class="host-badge">HOST</span>';
    }

    nameHTML += '</span>';

    li.innerHTML = nameHTML;

    // Add kick button if current user is host and this is not the current user
    if (isHost && member.user_id !== currentUserId) {
      const kickBtn = document.createElement('button');
      kickBtn.innerText = 'Kick';
      kickBtn.className = 'kick-button';
      kickBtn.onclick = () => {
        if (confirm(`Are you sure you want to kick ${member.email}?`)) {
          kickCallback(member.user_id);
        }
      };
      li.appendChild(kickBtn);
    }

    participantsList.appendChild(li);
  });
}

export function showHostControls(isHost) {
  // Show host status in the room title
  const hostIndicator = document.getElementById('host-indicator');
  if (hostIndicator) {
    hostIndicator.style.display = isHost ? 'inline' : 'none';
  }

  // Could add more host-specific UI elements here
  if (isHost) {
    console.log('Host controls enabled');
  } else {
    console.log('Participant mode - controls disabled');
  }
}
