import { CV_CONFIG, createApiHeaders } from '../config/cvConfig.js'

/**
 * API Service for CV operations
 * Centralizes all API calls with consistent error handling
 */
export class ApiService {
  static async saveCv(cvData, cvId = null, status = 'draft') {
    const endpoint = cvId ? `${CV_CONFIG.api.cvs}/${cvId}` : CV_CONFIG.api.cvs
    const method = cvId ? 'PATCH' : 'POST'
    
    const response = await fetch(endpoint, {
      method,
      headers: createApiHeaders(),
      body: JSON.stringify({
        cv: cvData,
        status
      })
    })

    if (!response.ok) {
      const errorData = await response.json().catch(() => ({}))
      throw new Error(errorData.message || `Failed to save CV: ${response.status}`)
    }

    return await response.json()
  }

  static async loadCv(cvId) {
    const response = await fetch(`${CV_CONFIG.api.cvs}/${cvId}`, {
      method: 'GET',
      headers: createApiHeaders()
    })

    if (!response.ok) {
      const errorText = await response.text()
      throw new Error(`Failed to load CV: ${response.status} - ${errorText}`)
    }

    return await response.json()
  }

  static async saveDraft(cvData, draftName = null) {
    const response = await fetch(CV_CONFIG.api.saveDraft, {
      method: 'POST',
      headers: createApiHeaders(),
      body: JSON.stringify({
        ...cvData,
        draft_name: draftName
      })
    })

    if (!response.ok) {
      const errorData = await response.json().catch(() => ({}))
      throw new Error(errorData.error || 'Failed to save draft')
    }

    return await response.json()
  }

  static async checkReferences(cvId) {
    const response = await fetch(`${CV_CONFIG.api.cvs}/${cvId}/references`, {
      method: 'GET',
      headers: createApiHeaders()
    })

    if (!response.ok) {
      throw new Error(`Failed to check references: ${response.statusText}`)
    }

    return await response.json()
  }
}