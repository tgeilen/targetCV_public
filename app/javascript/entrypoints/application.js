// Entry point for the build script in your package.json
import "../application.css"
import "@hotwired/turbo-rails"
import "../controllers"

// Handle CV Creator component mounting
import { createApp } from 'vue'
import CvCreatorWithPreview from '../CvCreatorWithPreview.vue'

// Check if we're on a CV creator page and mount the component
document.addEventListener('DOMContentLoaded', () => {
  const cvCreatorElement = document.getElementById('cv-creator-with-preview')
  
  if (cvCreatorElement) {
    console.log('🎯 Mounting CV Creator component')
    
    // Get configuration from window object (set by Rails view)
    const config = window.cvCreatorConfig || {}
    
    const app = createApp(CvCreatorWithPreview, {
      cvId: config.cvId,
      initialData: config.initialData || null,
      useClientPreview: true,
      directMode: false
    })
    
    app.mount('#cv-creator-with-preview')
    console.log('✅ CV Creator component mounted successfully')
  }
})

// Note: Vue SPA is now handled by spa.js
// This file is kept for potential non-SPA pages or legacy support