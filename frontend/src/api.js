// frontend/src/api.js
import { getAuthHeader } from './auth.js';

// Използваме относителен път, защото разчитаме на Vite проксито
const API_BASE = '/api';

// Helper to add auth headers to requests
function getHeaders(additionalHeaders = {}) {
  return {
    ...getAuthHeader(),
    ...additionalHeaders
  };
}

export async function getVideos() {
  const response = await fetch(`${API_BASE}/videos`);
  if (!response.ok) throw new Error("Failed to fetch videos");
  return response.json();
}

export async function deleteVideo(videoId) {
  const response = await fetch(`${API_BASE}/videos/${videoId}`, {
    method: 'DELETE',
    headers: getHeaders()
  });
  if (!response.ok) throw new Error("Failed to delete video");
  return response.json();
}

export async function createRoom(videoId) {
  const response = await fetch(`${API_BASE}/videos/${videoId}/room`, {
    method: 'POST',
    headers: getHeaders()
  });
  if (!response.ok) throw new Error("Failed to create room");
  return response.json();
}

export async function getRoom(roomId) {
  const response = await fetch(`${API_BASE}/rooms/${roomId}`);
  if (!response.ok) throw new Error("Room not found");
  return response.json();
}

export async function createVideo(formData, onProgress) {

  return new Promise((resolve, reject) => {

    const xhr = new XMLHttpRequest();

 

    // Track upload progress

    if (onProgress) {

      xhr.upload.addEventListener('progress', (e) => {

        if (e.lengthComputable) {

          const percentComplete = (e.loaded / e.total) * 100;

          onProgress(percentComplete);

        }

      });

    }

 

    // Handle completion

    xhr.addEventListener('load', () => {

      if (xhr.status >= 200 && xhr.status < 300) {

        try {

          const response = JSON.parse(xhr.responseText);

          resolve(response);

        } catch (e) {

          reject(new Error("Failed to parse response"));

        }

      } else {

        reject(new Error("Failed to upload video"));

      }

    });

 

    // Handle errors

    xhr.addEventListener('error', () => {

      reject(new Error("Network error during upload"));

    });

 

    // Setup and send request

    xhr.open('POST', `${API_BASE}/videos`);

 

    // Add auth headers

    const headers = getHeaders();

    Object.keys(headers).forEach(key => {

      xhr.setRequestHeader(key, headers[key]);

    });

 

    xhr.send(formData);

  });
}

export async function createVideoFromGoogleDrive(title, googleDriveUrl) {
  const response = await fetch(`${API_BASE}/videos/from-google-drive`, {
    method: 'POST',
    headers: {
      ...getHeaders(),
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({ title, google_drive_url: googleDriveUrl })
  });
  if (!response.ok) {
    const error = await response.json();
    throw new Error(error.error || "Failed to add video from Google Drive");
  }
  return response.json();
}

export async function getSubtitles(videoId) {
  const response = await fetch(`${API_BASE}/videos/${videoId}/subtitles`, {

    headers: getHeaders()

  });
  if (!response.ok) throw new Error("Failed to fetch subtitles");
  return response.json();
}

export async function createSubtitle(videoId, formData) {
  const response = await fetch(`${API_BASE}/videos/${videoId}/subtitles`, {
    method: 'POST',
    headers: getHeaders(),
    body: formData
  });
  if (!response.ok) throw new Error("Failed to upload subtitle");
  return response.json();
}

// ===================================
// AUTH API FUNCTIONS
// ===================================

export async function register(email, password) {
  const response = await fetch(`${API_BASE}/users/register`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password })
  });
  if (!response.ok) {
    const error = await response.json();
    throw new Error(JSON.stringify(error.errors || error.error || "Registration failed"));
  }
  return response.json();
}

export async function login(email, password) {
  const response = await fetch(`${API_BASE}/sessions/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password })
  });
  if (!response.ok) {
    const error = await response.json();
    throw new Error(error.error || "Login failed");
  }
  return response.json();
}

export async function logout() {
  const response = await fetch(`${API_BASE}/sessions/logout`, {
    method: 'DELETE',
    headers: getHeaders()
  });
  return response.ok;
}

export async function getCurrentUser() {
  const response = await fetch(`${API_BASE}/sessions/me`, {
    headers: getHeaders()
  });
  if (!response.ok) return null;
  const data = await response.json();
  return data.data;
}

// ===================================
// ROOM MEMBER API FUNCTIONS
// ===================================

export async function getRoomMembers(roomId) {
  const response = await fetch(`${API_BASE}/rooms/${roomId}/members`, {
    headers: getHeaders()
  });
  if (!response.ok) throw new Error("Failed to fetch room members");
  return response.json();
}

export async function kickRoomMember(roomId, userId) {
  const response = await fetch(`${API_BASE}/rooms/${roomId}/members/${userId}`, {
    method: 'DELETE',
    headers: getHeaders()
  });
  if (!response.ok) throw new Error("Failed to kick user");
  return response.json();
}
