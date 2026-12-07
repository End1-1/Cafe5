import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import { resolve } from 'path'

export default defineConfig({
  plugins: [vue()],
  base: './',
  build: {
    outDir: resolve(__dirname, '../site'),
    emptyOutDir: false,
    assetsDir: 'assets',
  },
  server: {
    port: 5173,
    proxy: {
      '/engine': {
        target: 'http://127.0.0.1',
        changeOrigin: true,
      },
      '/media': {
        target: 'http://127.0.0.1',
        changeOrigin: true,
      },
    },
  },
})
