// frontend/vite.config.js

import { defineConfig } from 'vite'

export default defineConfig({
  server: {
    // Тази настройка позволява на Vite да бъде достъпен в мрежата
    host: true,
    port: 5173,
    // Allow Cloudflare Tunnel and other external hosts
    allowedHosts: 'all',
    proxy: {
      // Всички заявки, които започват с /api, ще бъдат препратени
      '/api': {
        // Към твоя Phoenix сървър
        target: 'http://localhost:4000',
        // Тези две опции са важни за правилната работа на проксито
        changeOrigin: true,
        secure: false,
      }
    }
  }
})