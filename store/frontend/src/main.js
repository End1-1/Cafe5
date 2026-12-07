import { createApp } from 'vue'
import './style.css'
import './i18n.js'
import App from './App.vue'
import { syncRoute } from './router.js'

syncRoute()
createApp(App).mount('#app')
