import { createApp } from 'vue'
import Signup from '../components/Signup.vue'

document.addEventListener('DOMContentLoaded', () => {
  const element = document.getElementById('signup')
  if (element) {
    const app = createApp(Signup)
    app.mount('#signup')
  }
}) 