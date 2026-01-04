// frontend/src/socket.js

import { Socket } from "phoenix";
import * as auth from './auth.js';

let channel = null;
let currentSocket = null;

// Тази функция установява връзката и се присъединява към канала
export function connectToChannel(roomId, onJoinCallback) {
  // Get current user
  const user = auth.getUser();
  if (!user) {
    console.error("Cannot connect to channel: user not authenticated");
    return null;
  }

  // Disconnect existing channel if any
  if (channel) {
    channel.leave();
  }
  if (currentSocket) {
    currentSocket.disconnect();
  }

  // Create WebSocket URL dynamically based on current page location
  // This works through Cloudflare Tunnel and locally
  const protocol = window.location.protocol === 'https:' ? 'wss:' : 'ws:';
  const host = window.location.host; // includes port if present
  const socketUrl = `${protocol}//${host}/socket`;

  console.log('Connecting to WebSocket:', socketUrl);

  // Създаваме сокет връзка към Phoenix сървъра
  currentSocket = new Socket(socketUrl, { params: { userToken: "123" } });
  currentSocket.connect();

  // Създаваме канал за конкретната стая, passing user_id
  channel = currentSocket.channel(`room:${roomId}`, { user_id: user.id });

  // Присъединяваме се към канала
  channel.join()
    .receive("ok", (response) => {
      console.log(`Joined channel "room:${roomId}" successfully!`, response);
      if (onJoinCallback) {
        onJoinCallback(response);
      }
    })
    .receive("error", (resp) => console.error("Failed to join channel.", resp));

  return channel;
}

// Тази функция изпраща събитие към сървъра
export function push(event, payload) {
  if (channel) {
    channel.push(event, payload)
      .receive("ok", () => console.log(`Pushed '${event}' successfully.`))
      .receive("error", (reasons) => console.error(`Failed to push '${event}'`, reasons));
  } else {
    console.error("Cannot push event, channel is not connected.");
  }
}

// Get the current channel instance
export function getChannel() {
  return channel;
}

// Kick a user from the room (host only)
export function kickUser(userId) {
  console.log('[Socket] kickUser called with:', userId);
  console.log('[Socket] Channel exists:', !!channel);

  if (channel) {
    console.log('[Socket] Pushing kick_user event...');
    channel.push("kick_user", { user_id: userId })
      .receive("ok", (response) => {
        console.log(`[Socket] User ${userId} kicked successfully.`, response);
      })
      .receive("error", (reasons) => {
        console.error(`[Socket] Failed to kick user:`, reasons);
      });
  } else {
    console.error('[Socket] No channel available to send kick command');
  }
}

// Disconnect from the current channel and socket
export function disconnectFromChannel() {
  console.log('[Socket] Disconnecting from channel...');

  if (channel) {
    console.log('[Socket] Leaving channel...');
    channel.leave();
    channel = null;
  }

  if (currentSocket) {
    console.log('[Socket] Disconnecting socket...');
    currentSocket.disconnect();
    currentSocket = null;
  }

  console.log('[Socket] Disconnected successfully');
}