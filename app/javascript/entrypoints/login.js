import { createApp } from 'vue'
import Login from '../components/Login.vue'

document.addEventListener('DOMContentLoaded', () => {
  const element = document.getElementById('login')
  if (element) {
    const app = createApp(Login)
    app.mount('#login')
  }
}) 