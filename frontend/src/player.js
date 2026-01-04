// frontend/src/player.js
import Hls from 'hls.js';
import Plyr from 'plyr';
import 'plyr/dist/plyr.css';

let hlsInstance = null;
let plyrInstance = null;

/**
 * Recreate the video element to ensure clean state
 * @param {HTMLVideoElement} oldVideoElement - The old video element
 * @returns {HTMLVideoElement} The new video element
 */
function recreateVideoElement(oldVideoElement) {
  console.log('[Player] Recreating video element for clean state');

  const parent = oldVideoElement.parentNode;
  const newVideo = document.createElement('video');

  // Copy attributes
  newVideo.id = oldVideoElement.id;
  newVideo.className = oldVideoElement.className;
  newVideo.crossOrigin = 'anonymous';

  // Copy subtitle tracks
  const tracks = oldVideoElement.querySelectorAll('track');
  tracks.forEach(track => {
    const newTrack = track.cloneNode(true);
    newVideo.appendChild(newTrack);
    console.log('[Player] Copied track:', track.label);
  });

  // Replace in DOM
  parent.replaceChild(newVideo, oldVideoElement);
  console.log('[Player] Video element recreated');

  return newVideo;
}

/**
 * Initialize video player with HLS support and Plyr controls
 * @param {HTMLVideoElement} videoElement - The video element
 * @param {string} videoUrl - The video URL (can be .m3u8 or regular video)
 */
export function initializePlayer(videoElement, videoUrl) {
  console.log('[Player] Initializing player with URL:', videoUrl);

  // Clean up existing instances
  if (plyrInstance) {
    console.log('[Player] Destroying existing Plyr instance');
    plyrInstance.destroy();
    plyrInstance = null;
  }

  if (hlsInstance) {
    console.log('[Player] Destroying existing HLS instance');
    hlsInstance.destroy();
    hlsInstance = null;
  }

  // Recreate video element to ensure completely clean state
  videoElement = recreateVideoElement(videoElement);

  console.log('[Player] Ready to initialize with new source');

  // Check if it's an HLS manifest
  if (videoUrl.endsWith('.m3u8')) {
    // Use HLS.js for HLS playback
    if (Hls.isSupported()) {
      hlsInstance = new Hls({
        debug: false,
        enableWorker: true,
        lowLatencyMode: false,
      });

      hlsInstance.loadSource(videoUrl);
      hlsInstance.attachMedia(videoElement);

      hlsInstance.on(Hls.Events.MANIFEST_PARSED, function () {
        console.log('HLS manifest loaded, ready to play');
        // Initialize Plyr after HLS is ready
        initPlyr(videoElement);
      });

      hlsInstance.on(Hls.Events.ERROR, function (event, data) {
        console.error('HLS error:', data);
        if (data.fatal) {
          switch (data.type) {
            case Hls.ErrorTypes.NETWORK_ERROR:
              console.error('Fatal network error, trying to recover');
              hlsInstance.startLoad();
              break;
            case Hls.ErrorTypes.MEDIA_ERROR:
              console.error('Fatal media error, trying to recover');
              hlsInstance.recoverMediaError();
              break;
            default:
              console.error('Cannot recover from fatal error');
              hlsInstance.destroy();
              break;
          }
        }
      });
    } else if (videoElement.canPlayType('application/vnd.apple.mpegurl')) {
      // Native HLS support (Safari)
      videoElement.src = videoUrl;
      initPlyr(videoElement);
    } else {
      console.error('HLS is not supported in this browser');
      alert('HLS playback is not supported in your browser. Please use a modern browser.');
    }
  } else {
    // Regular video (MP4, etc.)
    videoElement.src = videoUrl;
    initPlyr(videoElement);
  }
}

/**
 * Initialize Plyr player with custom controls
 */
function initPlyr(videoElement) {
  plyrInstance = new Plyr(videoElement, {
    controls: [
      'play-large',
      'play',
      'progress',
      'current-time',
      'duration',
      'mute',
      'volume',
      'captions',
      'settings',
      'fullscreen'
    ],
    settings: ['captions', 'quality', 'speed'],
    captions: {
      active: false,
      update: true,
      language: 'auto'
    },
    keyboard: {
      focused: true,
      global: true
    }
  });

  // Auto-enable first subtitle track when available
  plyrInstance.on('ready', () => {
    const tracks = videoElement.textTracks;
    console.log(`[Plyr] Player ready. Text tracks available: ${tracks.length}`);

    for (let i = 0; i < tracks.length; i++) {
      console.log(`[Plyr] Track ${i}: ${tracks[i].label} (${tracks[i].language}) - kind: ${tracks[i].kind}`);
    }

    if (tracks.length > 0) {
      // Enable first track by default
      tracks[0].mode = 'showing';
      plyrInstance.currentTrack = 0;
      console.log(`[Plyr] Enabled first track: ${tracks[0].label}`);
    } else {
      console.warn('[Plyr] No subtitle tracks found!');
    }
  });

  console.log('[Plyr] Plyr instance created successfully');
  return plyrInstance;
}

/**
 * Get the current Plyr instance
 */
export function getPlayer() {
  return plyrInstance;
}

/**
 * Refresh subtitle tracks (call after uploading new subtitles)
 */
export function refreshSubtitles(videoElement) {
  if (plyrInstance) {
    // Trigger Plyr to re-detect subtitle tracks
    plyrInstance.captions.update();
  }
}

/**
 * Destroy HLS and Plyr instances on cleanup
 */
export function destroyPlayer() {
  if (plyrInstance) {
    plyrInstance.destroy();
    plyrInstance = null;
  }

  if (hlsInstance) {
    hlsInstance.destroy();
    hlsInstance = null;
  }
}
