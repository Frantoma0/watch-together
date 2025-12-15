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

export function showHomeScreen() {
  watchScreen.style.display = 'none';
  homeScreen.style.display = 'block';
}

export async function showWatchScreen({ id, title, storage_path, manifest_path, status }) {
  homeScreen.style.display = 'none';
  watchScreen.style.display = 'block';
  roomTitle.innerText = `Now Watching: ${title}`;

  // Clear existing subtitle tracks
  const existingTracks = player.querySelectorAll('track');
  existingTracks.forEach(track => track.remove());

  // Determine which video source to use
  let videoUrl;
  if (status === 'ready' && manifest_path) {
    // Use HLS manifest if transcoding is complete
    videoUrl = `http://localhost:4000${manifest_path}`;
    console.log('Using HLS stream:', videoUrl);
  } else {
    // Fall back to original video
    videoUrl = `http://localhost:4000${storage_path}`;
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
      track.src = `http://localhost:4000${subtitle.storage_path}`;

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
    
    shareLinkContainer.innerHTML = `<b>Share this link:</b> <input type="text" value="${url.href}" readonly size="70">`;
}

export function updateVideoList(videos) {
  videoList.innerHTML = '';
  videos.forEach(video => {
    const li = document.createElement('li');
    li.style.marginBottom = '15px';

    const createButton = document.createElement('button');
    createButton.innerText = 'Create Room';
    createButton.dataset.videoId = video.id;

    const subtitleButton = document.createElement('button');
    subtitleButton.innerText = 'Add Subtitle';
    subtitleButton.dataset.videoId = video.id;
    subtitleButton.className = 'add-subtitle-btn';
    subtitleButton.style.marginLeft = '10px';

    li.innerHTML = `<strong>${video.title}</strong> (Status: ${video.status}) `;
    li.appendChild(createButton);
    li.appendChild(subtitleButton);
    videoList.appendChild(li);
  });
}