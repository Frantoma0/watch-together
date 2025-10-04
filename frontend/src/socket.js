// frontend/src/socket.js

import { Socket } from "phoenix";

let channel = null;

// Тази функция установява връзката и се присъединява към канала
export function connectToChannel(roomId) {
  // Създаваме сокет връзка към Phoenix сървъра
  const socket = new Socket("ws://localhost:4000/socket", { params: { userToken: "123" } });
  socket.connect();

  // Създаваме канал за конкретната стая
  channel = socket.channel(`room:${roomId}`, {});

  // Присъединяваме се към канала
  channel.join()
    .receive("ok", () => console.log(`Joined channel "room:${roomId}" successfully!`))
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