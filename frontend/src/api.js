// frontend/src/api.js

// Използваме относителен път, защото разчитаме на Vite проксито
const API_BASE = '/api'; 

export async function getVideos() {
  const response = await fetch(`${API_BASE}/videos`);
  if (!response.ok) throw new Error("Failed to fetch videos");
  return response.json();
}

export async function createRoom(videoId) {
  const response = await fetch(`${API_BASE}/videos/${videoId}/room`, { method: 'POST' });
  if (!response.ok) throw new Error("Failed to create room");
  return response.json();
}

export async function getRoom(roomId) {
  const response = await fetch(`${API_BASE}/rooms/${roomId}`);
  if (!response.ok) throw new Error("Room not found");
  return response.json();
}
export async function createVideo(formData) {
    const response = await fetch(`${API_BASE}/videos`, {
        method: 'POST',
        body: formData
    });
    if (!response.ok) throw new Error("Failed to upload video");
    return response.json();
}

export async function getSubtitles(videoId) {
  const response = await fetch(`${API_BASE}/videos/${videoId}/subtitles`);
  if (!response.ok) throw new Error("Failed to fetch subtitles");
  return response.json();
}

export async function createSubtitle(videoId, formData) {
  const response = await fetch(`${API_BASE}/videos/${videoId}/subtitles`, {
    method: 'POST',
    body: formData
  });
  if (!response.ok) throw new Error("Failed to upload subtitle");
  return response.json();
}