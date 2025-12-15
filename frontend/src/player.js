// frontend/src/player.js
import Hls from 'hls.js';

let hlsInstance = null;

/**
 * Initialize video player with HLS support
 * @param {HTMLVideoElement} videoElement - The video element
 * @param {string} videoUrl - The video URL (can be .m3u8 or regular video)
 */
export function initializePlayer(videoElement, videoUrl) {
  // Clean up existing HLS instance
  if (hlsInstance) {
    hlsInstance.destroy();
    hlsInstance = null;
  }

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
    } else {
      console.error('HLS is not supported in this browser');
      alert('HLS playback is not supported in your browser. Please use a modern browser.');
    }
  } else {
    // Regular video (MP4, etc.)
    videoElement.src = videoUrl;
  }
}

/**
 * Destroy HLS instance on cleanup
 */
export function destroyPlayer() {
  if (hlsInstance) {
    hlsInstance.destroy();
    hlsInstance = null;
  }
}
