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

  console.log('[UI] ===== showWatchScreen START =====');
  console.log('[UI] Showing watch screen for:', title);
  homeScreen.style.display = 'none';
  watchScreen.style.display = 'block';
  roomTitle.innerText = `Now Watching: ${title}`;
  console.log('[UI] Screen states - home:', homeScreen.style.display, 'watch:', watchScreen.style.display);

 

  // Clear existing subtitle tracks

  const existingTracks = player.querySelectorAll('track');

  existingTracks.forEach(track => track.remove());

 

  try {

    const subtitlesResponse = await api.getSubtitles(id);

    const subtitles = subtitlesResponse.data;

 
    console.log(`[Subtitles] Found ${subtitles.length} subtitle track(s) for video ${id}:`, subtitles);

 

    subtitles.forEach((subtitle, index) => {

      const track = document.createElement('track');

      track.kind = 'captions'; // Changed from 'subtitles' to 'captions' for better Plyr support

      track.label = subtitle.label;

      track.srclang = subtitle.language;

      track.src = subtitle.storage_path;

 

      // Set first subtitle as default

      if (index === 0) {

        track.default = true;

      }

 

      player.appendChild(track);

      console.log(`[Subtitles] Added track: ${subtitle.label} (${subtitle.language}) - ${subtitle.storage_path}`);

    });

 

    // Log all tracks on the video element

    console.log(`[Subtitles] Video element now has ${player.querySelectorAll('track').length} track(s)`);

  } catch (error) {

    console.error('[Subtitles] Error loading subtitles:', error);

  }

 

  // Determine which video source to use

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

 

  // Initialize player AFTER subtitles are added

  initializePlayer(player, videoUrl);
  console.log('[UI] ===== showWatchScreen END =====');
}

 

export function displayShareLink(roomId, video) {
  shareLinkContainer.innerHTML = `

  <strong>Share this room</strong>

  <input type="text" class="share-input" value="${roomId}" readonly onclick="this.select()">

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

    subtitleButton.className = 'add-subtitle-btn button-secondary';

    const thumbnailHTML = video.thumbnail_path
    ? `<img src="${video.thumbnail_path}" alt="${video.title}" class="video-thumbnail-img" onerror="this.style.display='none'; this.parentElement.classList.add('no-thumbnail');">`
    : '';


  // Create card HTML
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

  console.log('[UI] updateParticipantList called with:', { members, isHost, currentUserId });

 

  if (!participantsList) {

    console.error('[UI] participantsList element not found!');

    return;

  }

 

  participantsList.innerHTML = '';

 

  if (!members || members.length === 0) {

    console.log('[UI] No members to display');

    participantsList.innerHTML = '<li class="participant-item text-center">No participants yet</li>';

    return;

  }

 

  console.log('[UI] Rendering', members.length, 'participants');
 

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

      console.log('[UI] Creating kick button for user:', member.email, member.user_id);

      const kickBtn = document.createElement('button');

      kickBtn.innerText = 'Kick';

      kickBtn.className = 'kick-button';

      kickBtn.onclick = () => {

        console.log('[UI] Kick button clicked for user:', member.email, member.user_id);

        if (confirm(`Are you sure you want to kick ${member.email}?`)) {

          console.log('[UI] User confirmed kick, calling kickCallback');

          kickCallback(member.user_id);

        } else {

          console.log('[UI] User cancelled kick');

        }

      };

      li.appendChild(kickBtn);

      console.log('[UI] Kick button appended to list item');

    } else {

      console.log('[UI] NOT creating kick button - isHost:', isHost, 'isSelf:', member.user_id === currentUserId);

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