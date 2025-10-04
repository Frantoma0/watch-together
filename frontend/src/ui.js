// frontend/src/ui.js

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

export function showWatchScreen({ title, storage_path }) {
  homeScreen.style.display = 'none';
  watchScreen.style.display = 'block';
  roomTitle.innerText = `Now Watching: ${title}`;
  player.src = `http://localhost:4000${storage_path}`;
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
    const createButton = document.createElement('button');
    createButton.innerText = 'Create Room';
    createButton.dataset.videoId = video.id;
    
    li.innerHTML = `<strong>${video.title}</strong> (Status: ${video.status}) `;
    li.appendChild(createButton);
    videoList.appendChild(li);
  });
}