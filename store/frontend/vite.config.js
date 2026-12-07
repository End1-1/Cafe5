import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import { resolve } from 'path'

export default defineConfig({
  plugins: [vue()],
  // Served from Apache DocumentRoot web.picassoapp as http://127.0.0.1/store/
  base: '/store/',
  build: {
    outDir: resolve(__dirname, '../../web.picassoapp/store'),
    emptyOutDir: true,
    assetsDir: 'assets',
  },
  server: {
    port: 5180,
    proxy: {
      '/engine': {
        target: 'http://127.0.0.1',
        changeOrigin: true,
      },
    },
  },
})

