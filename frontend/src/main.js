import './style.css';
import * as ui from './ui.js';
import * as api from './api.js';
import * as socket from './socket.js';
import * as auth from './auth.js';

// ======================================================
// 1. ГЛОБАЛНИ ПРОМЕНЛИВИ И РЕФЕРЕНЦИИ
// ======================================================
let isSyncing = false;
let isHost = false;
let currentRoomId = null;
let currentVideoId = null;
const authScreen = document.getElementById('auth-screen');
const homeScreen = document.getElementById('home-screen');
const watchScreen = document.getElementById('watch-screen');
const loginForm = document.getElementById('login-form');
const registerForm = document.getElementById('register-form');
const loginFormContainer = document.getElementById('login-form-container');
const registerFormContainer = document.getElementById('register-form-container');
const showRegisterLink = document.getElementById('show-register');
const showLoginLink = document.getElementById('show-login');
const logoutBtn = document.getElementById('logout-btn');
const userEmailSpan = document.getElementById('user-email');
const uploadForm = document.getElementById('upload-form');
const videoList = document.getElementById('video-list');
const joinRoomBtn = document.getElementById('join-room-btn');
const roomCodeInput = document.getElementById('room-code-input');
const player = document.getElementById('player');

// ======================================================
// 2. AUTH LOGIC
// ======================================================

// Show/hide login and register forms
showRegisterLink.addEventListener('click', (e) => {
  e.preventDefault();
  loginFormContainer.style.display = 'none';
  registerFormContainer.style.display = 'block';
});

showLoginLink.addEventListener('click', (e) => {
  e.preventDefault();
  registerFormContainer.style.display = 'none';
  loginFormContainer.style.display = 'block';
});

// Handle registration
registerForm.addEventListener('submit', async (e) => {
  e.preventDefault();
  const email = document.getElementById('register-email').value;
  const password = document.getElementById('register-password').value;

  try {
    const response = await api.register(email, password);
    auth.saveAuth(response.data.token, response.data);
    showHomeScreenAuthenticated();
    alert('Registration successful!');
  } catch (error) {
    alert('Registration failed: ' + error.message);
    console.error(error);
  }
});

// Handle login
loginForm.addEventListener('submit', async (e) => {
  e.preventDefault();
  const email = document.getElementById('login-email').value;
  const password = document.getElementById('login-password').value;

  try {
    const response = await api.login(email, password);
    auth.saveAuth(response.data.token, response.data);
    showHomeScreenAuthenticated();
  } catch (error) {
    alert('Login failed: ' + error.message);
    console.error(error);
  }
});

// Handle logout
logoutBtn.addEventListener('click', async () => {
  await api.logout();
  auth.clearAuth();
  location.reload();
});

function showAuthScreen() {
  // Hide all other screens
  homeScreen.style.display = 'none';
  watchScreen.style.display = 'none';

  // Show auth screen
  authScreen.style.display = 'block';
}

async function showHomeScreenAuthenticated() {
  // Hide all other screens
  authScreen.style.display = 'none';
  watchScreen.style.display = 'none';

  // Show home screen
  homeScreen.style.display = 'block';

  const user = auth.getUser();
  if (user) {
    userEmailSpan.textContent = user.email;
  }

  // Load videos
  try {
    const videosResponse = await api.getVideos();
    ui.updateVideoList(videosResponse.data);
  } catch (error) {
    console.error(error);
    alert("Could not load video list from the server.");
  }
}

// ======================================================
// 3. VIDEO SYNC LOGIC
// ======================================================

function setupVideoEventListeners(channel) {
    player.addEventListener("play", () => {
        if (isSyncing) { isSyncing = false; return; }
        // Any user can control playback now!
        socket.push("play", { time: player.currentTime });
    });
    player.addEventListener("pause", () => {
        if (isSyncing) { isSyncing = false; return; }
        // Any user can control playback now!
        socket.push("pause", { time: player.currentTime });
    });
    player.addEventListener("seeked", () => {
        if (isSyncing) { isSyncing = false; return; }
        // Any user can control playback now!
        socket.push("seek", { time: player.currentTime });
    });
}

function setupChannelEventListeners(channel) {
    channel.on("play", (payload) => {
        console.log("Received 'play' event:", payload);
        isSyncing = true;
        player.currentTime = payload.time;
        player.play();
    });
    channel.on("pause", (payload) => {
        console.log("Received 'pause' event:", payload);
        isSyncing = true;
        player.currentTime = payload.time;
        player.pause();
    });
    channel.on("seek", (payload) => {
        console.log("Received 'seek' event:", payload);
        isSyncing = true;
        player.currentTime = payload.time;
    });
    channel.on("user_joined", (payload) => {
        console.log("User joined:", payload.user_id);
        loadRoomMembers();
    });
    channel.on("user_left", (payload) => {
        console.log("User left:", payload.user_id);
        loadRoomMembers();
    });
    channel.on("user_kicked", (payload) => {
        console.log("User kicked:", payload.user_id);
        const currentUser = auth.getUser();
        if (currentUser && currentUser.id === payload.user_id) {
            alert("You have been kicked from the room");
            location.reload();
        } else {
            loadRoomMembers();
        }
    });
}

async function loadRoomMembers() {
    if (!currentRoomId) return;

    try {
        const response = await api.getRoomMembers(currentRoomId);
        const currentUser = auth.getUser();
        ui.updateParticipantList(response.data, isHost, currentUser ? currentUser.id : null, handleKickUser);
    } catch (error) {
        console.error("Failed to load room members:", error);
    }
}

async function handleKickUser(userId) {
    if (!currentRoomId) return;

    try {
        await socket.kickUser(userId);
        console.log(`Kicked user ${userId}`);
    } catch (error) {
        console.error("Failed to kick user:", error);
        alert("Failed to kick user");
    }
}

// ======================================================
// 4. VIDEO/SUBTITLE UPLOAD
// ======================================================

function handleSubtitleUpload(videoId) {
    const input = document.createElement('input');
    input.type = 'file';
    // Accept multiple subtitle formats - will be auto-converted to .vtt
    input.accept = '.vtt,.srt,.ass,.ssa,.sub';

    input.onchange = async (e) => {
        const file = e.target.files[0];
        if (!file) return;

        // Auto-detect language from filename (e.g., "movie.en.srt" -> "en")
        const { language, label } = detectLanguageFromFilename(file.name);

        // Show converting message if not .vtt
        const ext = file.name.split('.').pop().toLowerCase();
        const needsConversion = ext !== 'vtt';

        if (needsConversion) {
            alert(`Uploading ${ext.toUpperCase()} file. It will be automatically converted to VTT format...`);
        }

        const formData = new FormData();
        formData.append('language', language);
        formData.append('label', label);
        formData.append('file', file);

        try {
            await api.createSubtitle(videoId, formData);
            alert(needsConversion
                ? 'Subtitle converted and uploaded successfully!'
                : 'Subtitle uploaded successfully!');
        } catch (error) {
            alert('Failed to upload subtitle. See console for details.');
            console.error(error);
        }
    };

    input.click();
}

// Auto-detect language from subtitle filename
function detectLanguageFromFilename(filename) {
    // Common language code mappings
    const languageMap = {
        'en': 'English',
        'bg': 'Български',
        'es': 'Español',
        'fr': 'Français',
        'de': 'Deutsch',
        'it': 'Italiano',
        'pt': 'Português',
        'ru': 'Русский',
        'ja': '日本語',
        'zh': '中文',
        'ar': 'العربية',
        'hi': 'हिन्दी'
    };

    // Remove file extension
    const nameWithoutExt = filename.replace(/\.(vtt|srt|ass|ssa|sub)$/i, '');

    // Try to find language code pattern (e.g., ".en", ".bg", "_en", "_bg")
    const langMatch = nameWithoutExt.match(/[._-]([a-z]{2})$/i);

    if (langMatch) {
        const langCode = langMatch[1].toLowerCase();
        const langLabel = languageMap[langCode] || langCode.toUpperCase();
        return { language: langCode, label: langLabel };
    }

    // Default to Bulgarian if no language detected
    return { language: 'bg', label: 'Български' };
}

uploadForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    const formData = new FormData(uploadForm);

    // Get progress elements
    const progressContainer = document.getElementById('upload-progress-container');
    const progressBar = document.getElementById('upload-progress-bar');
    const progressText = document.getElementById('upload-progress-text');
    const submitButton = uploadForm.querySelector('button[type="submit"]');

    // Show progress bar and disable submit button
    progressContainer.style.display = 'block';
    submitButton.disabled = true;
    submitButton.textContent = 'Uploading...';

    try {
        await api.createVideo(formData, (percent) => {
            // Update progress bar
            progressBar.style.width = percent + '%';
            progressText.textContent = Math.round(percent) + '%';
        });

        // Upload complete
        progressText.textContent = 'Upload successful!';
        setTimeout(() => {
            alert('Upload successful!');
            uploadForm.reset();
            progressContainer.style.display = 'none';
            progressBar.style.width = '0%';
            progressText.textContent = '0%';
            submitButton.disabled = false;
            submitButton.textContent = 'Upload';
        }, 1000);

        const videosResponse = await api.getVideos();
        ui.updateVideoList(videosResponse.data);
    } catch (error) {
        alert('Upload failed. See console for details.');
        console.error(error);

        // Reset progress bar on error
        progressContainer.style.display = 'none';
        progressBar.style.width = '0%';
        progressText.textContent = '0%';
        submitButton.disabled = false;
        submitButton.textContent = 'Upload';
    }
});

// Google Drive video addition
const addGDriveBtn = document.getElementById('add-gdrive-btn');
const gdriveTitle = document.getElementById('gdrive-title');
const gdriveUrl = document.getElementById('gdrive-url');

addGDriveBtn.addEventListener('click', async () => {
    const title = gdriveTitle.value.trim();
    const url = gdriveUrl.value.trim();

    if (!title || !url) {
        alert('Please fill in both title and Google Drive link');
        return;
    }

    // Get progress elements
    const progressContainer = document.getElementById('gdrive-progress-container');
    const progressBar = document.getElementById('gdrive-progress-bar');

    addGDriveBtn.disabled = true;
    addGDriveBtn.textContent = 'Adding...';

    // Show progress bar with animation
    progressContainer.style.display = 'block';
    progressBar.style.width = '100%';

    try {
        await api.createVideoFromGoogleDrive(title, url);
        alert('Video added from Google Drive successfully! 🎉');
        gdriveTitle.value = '';
        gdriveUrl.value = '';
        const videosResponse = await api.getVideos();
        ui.updateVideoList(videosResponse.data);
    } catch (error) {
        alert(`Failed to add video: ${error.message}\n\nMake sure:\n1. The link is a valid Google Drive share link\n2. Sharing is set to "Anyone with the link"`);
        console.error(error);
    } finally {
        // Hide progress bar
        progressContainer.style.display = 'none';
        progressBar.style.width = '0%';
        addGDriveBtn.disabled = false;
        addGDriveBtn.textContent = 'Add Video';
    }
});

// ======================================================
// 5. ROOM LOGIC
// ======================================================

videoList.addEventListener('click', async (e) => {
    // Find the button element (could be clicked on SVG/icon inside button)
    const button = e.target.closest('button');

    if (button && button.dataset.videoId) {
        // Check if it's the delete button
        if (button.classList.contains('delete-video-btn')) {
            const videoId = button.dataset.videoId;
            const videoTitle = button.dataset.videoTitle;

            if (confirm(`Are you sure you want to delete "${videoTitle}"? This will permanently delete the video file, thumbnail, and all associated data.`)) {
                try {
                    await api.deleteVideo(videoId);
                    // Refresh video list
                    const videosResponse = await api.getVideos();
                    ui.updateVideoList(videosResponse.data);
                    alert('Video deleted successfully!');
                } catch (error) {
                    alert('Failed to delete video. See console for details.');
                    console.error(error);
                }
            }
            return;
        }

        // Check if it's the subtitle button
        if (button.classList.contains('add-subtitle-btn')) {
            const videoId = button.dataset.videoId;
            handleSubtitleUpload(videoId);
            return;
        }

        // Original "Create Room" logic
        button.disabled = true;
        button.innerText = 'Creating...';
        try {
            const videoId = button.dataset.videoId;
            const roomResponse = await api.createRoom(videoId);
            const roomId = roomResponse.data.room_id;
            currentRoomId = roomId;

            const videosResponse = await api.getVideos();
            const video = videosResponse.data.find(v => v.id == videoId);

            currentVideoId = video.id;
            ui.showWatchScreen(video);
            ui.displayShareLink(roomId, video);

            const channel = socket.connectToChannel(roomId, (response) => {
                // Room creator is always the host
                isHost = response.is_host || true;
                console.log("Joined as host:", isHost);

                // Load initial participant list
                loadRoomMembers();

                // Show host controls if applicable
                ui.showHostControls(isHost);
            });
            setupChannelEventListeners(channel);
            setupVideoEventListeners(channel);
        } catch (error) {
            alert('Could not create room. See console for details.');
            console.error(error);
            button.disabled = false;
            button.innerText = 'Create Room';
        }
    }
});

joinRoomBtn.addEventListener('click', async () => {
    const roomId = roomCodeInput.value.trim();
    if (!roomId) return alert('Please enter a room code.');

    joinRoomBtn.disabled = true;
    joinRoomBtn.innerText = 'Joining...';
    try {
        const roomResponse = await api.getRoom(roomId);
        const video = roomResponse.data.video;
        currentRoomId = roomId;

        currentVideoId = video.id;
        ui.showWatchScreen(video);

        const channel = socket.connectToChannel(roomId, (response) => {
            // Check if user is the host
            isHost = response.is_host || false;
            console.log("Joined room. Is host:", isHost);

            // Load initial participant list
            loadRoomMembers();

            // Show host controls if applicable
            ui.showHostControls(isHost);
        });
        setupChannelEventListeners(channel);
        setupVideoEventListeners(channel);
    } catch (error) {
        alert('Could not join room. Invalid code or server error.');
        console.error(error);
        joinRoomBtn.disabled = false;
        joinRoomBtn.innerText = 'Join Room';
    }
});

// ======================================================
// 6. INITIALIZATION
// ======================================================
async function initialize() {
    // Check if user is authenticated
    if (auth.isAuthenticated()) {
        // Verify token is still valid
        const user = await api.getCurrentUser();
        if (user) {
            // Check if there's a room to join from URL
            const urlParams = new URLSearchParams(window.location.search);
            const roomIdFromUrl = urlParams.get('roomId');
            if (roomIdFromUrl) {
                console.log(`Attempting to join room ${roomIdFromUrl} from URL...`);
                showHomeScreenAuthenticated();
                roomCodeInput.value = roomIdFromUrl;
                joinRoomBtn.click();
            } else {
                showHomeScreenAuthenticated();
            }
        } else {
            // Token invalid, clear and show auth
            auth.clearAuth();
            showAuthScreen();
        }
    } else {
        showAuthScreen();
    }
}

// ======================================================
// 7. LOGO CLICK HANDLERS
// ======================================================
// Make logos clickable to navigate home
const homeLogo = document.getElementById('home-logo');
const watchLogo = document.getElementById('watch-logo');

function handleLogoClick() {
    if (auth.isAuthenticated()) {
        // Navigate to home screen if authenticated
        showHomeScreenAuthenticated();
    } else {
        // Navigate to login screen if not authenticated
        showAuthScreen();
    }
}

if (homeLogo) {
    homeLogo.addEventListener('click', handleLogoClick);
}

if (watchLogo) {
    watchLogo.addEventListener('click', handleLogoClick);
}

// ======================================================
// 8. SUBTITLE TOGGLE FUNCTIONALITY
// ======================================================
const subtitleToggleBtn = document.getElementById('subtitle-toggle-btn');

if (subtitleToggleBtn) {
    subtitleToggleBtn.addEventListener('click', () => {
        const tracks = player.textTracks;

        // If no subtitles exist, offer to upload
        if (tracks.length === 0) {
            if (confirm('No subtitles available. Would you like to upload subtitles for this video?')) {
                if (currentVideoId) {
                    handleSubtitleUpload(currentVideoId);
                }
            }
            return;
        }

        // Check if any track is currently showing
        let anyShowing = false;
        for (let i = 0; i < tracks.length; i++) {
            if (tracks[i].mode === 'showing') {
                anyShowing = true;
                break;
            }
        }

        // Toggle all tracks
        if (anyShowing) {
            // Turn off all subtitles
            for (let i = 0; i < tracks.length; i++) {
                tracks[i].mode = 'hidden';
            }
            subtitleToggleBtn.classList.remove('active');
        } else {
            // Turn on the first subtitle track
            if (tracks.length > 0) {
                tracks[0].mode = 'showing';
                subtitleToggleBtn.classList.add('active');
            }
        }
    });
}

// Update subtitle button state when tracks change
player.addEventListener('loadedmetadata', () => {
    const tracks = player.textTracks;

    if (tracks.length === 0) {
        subtitleToggleBtn.classList.add('no-subtitles');
        subtitleToggleBtn.classList.remove('active');
        subtitleToggleBtn.title = 'Upload Subtitles';
    } else {
        subtitleToggleBtn.classList.remove('no-subtitles');
        subtitleToggleBtn.title = 'Toggle Subtitles';

        // Check if any track is showing
        let anyShowing = false;
        for (let i = 0; i < tracks.length; i++) {
            if (tracks[i].mode === 'showing') {
                anyShowing = true;
                break;
            }
        }

        if (anyShowing) {
            subtitleToggleBtn.classList.add('active');
        } else {
            subtitleToggleBtn.classList.remove('active');
        }
    }
});

initialize();
