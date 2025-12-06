// CV Creator Configuration Constants
export const CV_CONFIG = {
  // Auto-save settings for non-authenticated users
  autoSave: {
    interval: 3000, // 3 seconds
    expiryTime: 15 * 60 * 1000, // 15 minutes
    storageKey: 'cv-tool.com_autosave'
  },
  
  // PDF generation settings
  pdf: {
    margin: [10, 10, 10, 10],
    format: 'A4',
    orientation: 'portrait',
    quality: 0.95,
    scale: 3,
    pageWidth: '8.5in'
  },
  
  // UI timing settings
  ui: {
    debounceDelay: 300, // milliseconds
    messageTimeout: 5000, // 5 seconds
    componentRenderDelay: 200, // milliseconds
    highlightDuration: 2000 // 2 seconds
  },
  
  // API endpoints
  api: {
    cvs: '/api/cvs',
    generatePdf: '/api/cv/generate_pdf',
    saveDraft: '/api/cv/save_draft'
  }
}

// Helper function to get CSRF token
export const getCSRFToken = () => {
  const meta = document.querySelector('meta[name="csrf-token"]')
  return meta ? meta.getAttribute('content') : ''
}

// Helper function to create API headers
export const createApiHeaders = (additionalHeaders = {}) => ({
  'Content-Type': 'application/json',
  'Accept': 'application/json',
  'X-CSRF-Token': getCSRFToken(),
  ...additionalHeaders
})