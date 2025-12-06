<template>
  <div class="page-container" :class="{ 'dark': isDarkMode }">
    <!-- Header -->
    <header class="app-header sticky top-0 z-50 shadow-sm bg-white dark:bg-gray-800">
      <div class="section-container-header">
        <div class="flex justify-between items-center h-16">
          <div class="flex items-center">
            <router-link to="/" class="logo-link flex items-center">
              <img :src="logoImage" alt="cv-tool.com Logo" class="h-8 w-auto" />
            </router-link>
          </div>
          <div class="flex items-center space-x-4">
            <router-link to="/profile" class="btn-primary hidden sm:inline">
              Update Profile
            </router-link>
            <UserDropdown 
              :current-user="{ full_name: userName, email: userEmail }"
              @logout="handleLogout"
            />
          </div>
        </div>
      </div>
    </header>

    <!-- Main Content -->
    <main class="dashboard-main">
      <div class="dashboard-container">
        <!-- Loading State -->
        <div v-if="isLoading" class="loading-container">
          <div class="loading-spinner"></div>
          <p class="loading-text">Loading your CVs...</p>
        </div>

        <!-- Error State -->
        <div v-else-if="error" class="error-container">
          <svg class="w-12 h-12 text-red-500 mb-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
          </svg>
          <h3 class="error-title">Failed to load dashboard</h3>
          <p class="error-message">{{ error }}</p>
          <button @click="fetchDashboardData" class="btn-retry">
            Try Again
          </button>
        </div>

        <!-- Dashboard Content -->
        <div v-else class="dashboard-content">
          <!-- Welcome Header -->
          <div class="welcome-header">
            <h1 class="welcome-title">Welcome, {{ userName }}!</h1>
            <p class="welcome-subtitle">
              You have {{ totalCvs }} CV{{ totalCvs !== 1 ? 's' : '' }} created
            </p>
          </div>

          <!-- Create New CV Card -->
          <div class="create-cv-section">
            <div class="create-cv-card" @click="createNewCv">
              <div class="create-cv-icon">
                <svg class="w-12 h-12" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6"></path>
                </svg>
              </div>
              <h3 class="create-cv-title">Create New CV</h3>
              <p class="create-cv-description">Start building a new CV from scratch or using your saved profile data</p>
              <div class="create-cv-button">
                <span class="btn-text">Get Started</span>
                <svg class="w-4 h-4 ml-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7"></path>
                </svg>
              </div>
            </div>
          </div>


          <!-- Profile Guide Banner -->
          <router-link to="/profile" class="profile-guide-banner-link">
            <div class="profile-guide-banner">
              <div class="profile-guide-content">
                <div class="profile-guide-icon">
                  <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"></path>
                  </svg>
                </div>
                <div class="profile-guide-text">
                  <span class="profile-guide-message">
                    Save time by managing your 
                    <span class="profile-guide-link-text">profile information</span>
                    once and reuse it across all CVs
                  </span>
                </div>
                <div class="profile-guide-arrow">
                  <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7"></path>
                  </svg>
                </div>
              </div>
            </div>
          </router-link>

          <!-- Empty State -->
          <div v-if="cvGroups.length === 0" class="empty-state">
            <div class="empty-icon">
              <svg class="w-16 h-16 text-gray-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
              </svg>
            </div>
            <h3 class="empty-title">No CVs Created Yet</h3>
            <p class="empty-description">Create your first CV to get started on your job search journey</p>
            <button @click="createNewCv" class="btn-primary-lg">
              Create Your First CV
            </button>
          </div>

          <!-- CV Groups by Month/Year -->
          <div v-else class="cv-groups">
            <div v-for="group in cvGroups" :key="group.display_name" class="cv-group">
              <h2 class="group-title">{{ group.display_name }}</h2>
              <div class="cv-cards-grid">
                <div v-for="cv in group.cvs" :key="cv.id" class="cv-card">
                  <div class="cv-card-header">
                    <h3 class="cv-title">{{ cv.title || 'Untitled CV' }}</h3>
                    <div class="cv-actions">
                      <button @click="openEditModal(cv.id)" class="action-btn edit-btn" title="Edit CV Metadata">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.232 5.232l3.536 3.536m-2.036-5.036a2.5 2.5 0 113.536 3.536L6.5 21.036H3v-3.572L16.732 3.732z"></path>
                        </svg>
                      </button>
                      <button @click="openDuplicateModal(cv.id)" class="action-btn duplicate-btn" title="Duplicate CV">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 16H6a2 2 0 01-2-2V6a2 2 0 012-2h8a2 2 0 012 2v2m-6 12h8a2 2 0 002-2v-8a2 2 0 00-2-2h-8a2 2 0 00-2 2v8a2 2 0 002 2z"></path>
                        </svg>
                      </button>
                      <button @click="openDeleteConfirmModal(cv)" class="action-btn delete-btn" title="Delete CV">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path>
                        </svg>
                      </button>
                    </div>
                  </div>
                  
                  <div class="cv-card-body">
                    <div class="cv-meta">
                      <!-- CV Purpose/Target Information -->
                      <div class="cv-purpose-section mb-3">
                        <div class="meta-item">
                          <svg class="w-4 h-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 13.255A23.931 23.931 0 0112 15c-3.183 0-6.22-.62-9-1.745M16 6V4a2 2 0 00-2-2h-4a2 2 0 00-2-2v2m8 0V6a2 2 0 012 2v6M8 6V4a2 2 0 012-2h4a2 2 0 012 2v2m-8 0V6a2 2 0 00-2 2v6"></path>
                          </svg>
                          <span class="meta-text">
                            Target Role: 
                            <span v-if="cv.target_role" class="font-medium text-gray-700 dark:text-gray-300">{{ cv.target_role }}</span>
                            <span v-else class="text-gray-400 dark:text-gray-500 italic">Not specified</span>
                          </span>
                        </div>
                        
                        <div class="meta-item">
                          <svg class="w-4 h-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4"></path>
                          </svg>
                          <span class="meta-text">
                            Target Company: 
                            <span v-if="cv.target_company" class="font-medium text-gray-700 dark:text-gray-300">{{ cv.target_company }}</span>
                            <span v-else class="text-gray-400 dark:text-gray-500 italic">Not specified</span>
                          </span>
                        </div>
                      </div>

                      <!-- Subtle divider line -->
                      <div class="cv-section-divider"></div>

                      <!-- Description -->
                      <div class="cv-description mb-3">
                        <div class="meta-item">
                          <svg class="w-4 h-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
                          </svg>
                          <span class="meta-text text-sm leading-relaxed">
                            <span v-if="cv.description">{{ cv.description }}</span>
                            <span v-else class="text-gray-400 dark:text-gray-500 italic">No description added</span>
                          </span>
                        </div>
                      </div>
                    </div>

                    <!-- Creation Date - Bottom Right -->
                    <div class="cv-date-section">
                      <span class="meta-date">Created {{ cv.formatted_date }}</span>
                    </div>
                  </div>
                  
                  <!-- Card Footer with Action Buttons -->
                  <div class="cv-card-footer">
                    <button @click="editCv(cv.id)" class="btn-secondary-sm">
                      Edit CV
                    </button>
                    <button 
                      @click="downloadCv(cv.id)" 
                      class="btn-primary-sm"
                      :disabled="downloadingCvId === cv.id"
                    >
                      <span v-if="downloadingCvId === cv.id" class="flex items-center">
                        <svg class="inline w-4 h-4 mr-2 animate-spin" fill="none" viewBox="0 0 24 24">
                          <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                          <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                        </svg>
                        Downloading...
                      </span>
                      <span v-else>Download</span>
                    </button>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </main>

    <!-- CV Metadata Edit Modal -->
    <CvMetadataEditModal
      :is-open="isEditModalOpen"
      :cv-id="editingCvId"
      @close="closeEditModal"
      @updated="handleCvUpdated"
    />

    <!-- CV Duplicate Modal -->
    <CvDuplicateModal
      :is-open="isDuplicateModalOpen"
      :cv-id="duplicatingCvId"
      @close="closeDuplicateModal"
      @duplicated="handleCvDuplicated"
    />

    <!-- CV Delete Confirm Modal -->
    <CvDeleteConfirmModal
      :is-open="isDeleteConfirmModalOpen"
      :cv-data="deletingCvData"
      @close="closeDeleteConfirmModal"
      @confirm="handleCvDeleted"
    />

    <!-- Email Confirmation Required Modal -->
    <div v-if="showConfirmationModal" class="fixed inset-0 z-50 overflow-y-auto" aria-labelledby="modal-title" role="dialog" aria-modal="true">
      <div class="fixed inset-0 bg-gray-500 bg-opacity-75 transition-opacity"></div>
      
      <div class="flex items-center justify-center min-h-screen pt-4 px-4 pb-20 text-center sm:block sm:p-0">
        <span class="hidden sm:inline-block sm:align-middle sm:h-screen" aria-hidden="true">&#8203;</span>
        
        <div class="relative inline-block align-bottom bg-white dark:bg-gray-800 rounded-lg px-4 pt-5 pb-4 text-left overflow-hidden shadow-xl transform transition-all sm:my-8 sm:align-middle sm:max-w-md sm:w-full sm:p-6">
          <div class="sm:flex sm:items-start">
            <div class="mx-auto flex-shrink-0 flex items-center justify-center h-12 w-12 rounded-full bg-orange-100 dark:bg-orange-900 sm:mx-0 sm:h-10 sm:w-10">
              <svg class="h-6 w-6 text-orange-600 dark:text-orange-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 8l7.89 4.26a2 2 0 002.22 0L21 8M5 19h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z" />
              </svg>
            </div>
            <div class="mt-3 text-center sm:mt-0 sm:ml-4 sm:text-left">
              <h3 class="text-lg leading-6 font-medium text-gray-900 dark:text-white" id="modal-title">
                Email Confirmation Required
              </h3>
              <div class="mt-2">
                <p class="text-sm text-gray-500 dark:text-gray-400">
                  Please check your email at <strong>{{ userEmail }}</strong> and click the confirmation link to activate your account. You won't be able to access all features until your email is confirmed.
                </p>
              </div>
            </div>
          </div>
          
          <!-- Error message for resend attempts -->
          <div v-if="confirmationError" class="mt-4 bg-red-50 dark:bg-red-900 p-4 rounded-md">
            <div class="flex">
              <div class="flex-shrink-0">
                <svg class="h-5 w-5 text-red-400" viewBox="0 0 20 20" fill="currentColor">
                  <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd" />
                </svg>
              </div>
              <div class="ml-3">
                <h3 class="text-sm font-medium text-red-800 dark:text-red-200">
                  {{ confirmationError }}
                </h3>
              </div>
            </div>
          </div>

          <!-- Success message for resend attempts -->
          <div v-if="confirmationSuccess" class="mt-4 bg-green-50 dark:bg-green-900 p-4 rounded-md">
            <div class="flex">
              <div class="flex-shrink-0">
                <svg class="h-5 w-5 text-green-400" viewBox="0 0 20 20" fill="currentColor">
                  <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd" />
                </svg>
              </div>
              <div class="ml-3">
                <h3 class="text-sm font-medium text-green-800 dark:text-green-200">
                  Confirmation email sent! Please check your inbox.
                </h3>
              </div>
            </div>
          </div>
          
          <div class="mt-5 sm:mt-4 sm:flex sm:flex-row-reverse">
            <button
              @click="resendConfirmationEmail"
              :disabled="isResendingConfirmation"
              type="button"
              class="w-full inline-flex justify-center rounded-md border border-transparent shadow-sm px-4 py-2 bg-orange-600 text-base font-medium text-white hover:bg-orange-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-orange-500 sm:ml-3 sm:w-auto sm:text-sm disabled:opacity-50"
            >
              <svg 
                v-if="isResendingConfirmation" 
                class="animate-spin -ml-1 mr-3 h-5 w-5 text-white" 
                xmlns="http://www.w3.org/2000/svg" 
                fill="none" 
                viewBox="0 0 24 24"
              >
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              {{ isResendingConfirmation ? 'Sending...' : 'Resend Email' }}
            </button>
            <button
              @click="handleLogout"
              type="button"
              class="mt-3 w-full inline-flex justify-center rounded-md border border-gray-300 dark:border-gray-600 shadow-sm px-4 py-2 bg-white dark:bg-gray-700 text-base font-medium text-gray-700 dark:text-gray-300 hover:bg-gray-50 dark:hover:bg-gray-600 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-orange-500 sm:mt-0 sm:w-auto sm:text-sm"
            >
              Sign Out
            </button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import logoImage from '../assets/icons/cv-tool.png'
import CvMetadataEditModal from './CvMetadataEditModal.vue'
import CvDuplicateModal from './CvDuplicateModal.vue'
import CvDeleteConfirmModal from './CvDeleteConfirmModal.vue'
import { useCvDirectDownload } from '../composables/useCvDirectDownload'
import '../styles/dashboard-styles.css'
import UserDropdown from './UserDropdown.vue'

export default {
  name: 'Dashboard',
  components: {
    CvMetadataEditModal,
    CvDuplicateModal,
    CvDeleteConfirmModal,
    UserDropdown
  },
  setup() {
    const router = useRouter()
    const isDarkMode = ref(false)
    const isLoading = ref(true)
    const error = ref(null)
    const userName = ref('')
    const userEmail = ref('') // New reactive property for user email
    const totalCvs = ref(0)
    const cvGroups = ref([])
    
    // Use the direct download composable
    const { isDownloading, downloadError, downloadCvDirectly } = useCvDirectDownload()
    
    // Modal state
    const isEditModalOpen = ref(false)
    const editingCvId = ref(null)
    const isDuplicateModalOpen = ref(false)
    const duplicatingCvId = ref(null)
    const isDeleteConfirmModalOpen = ref(false)
    const deletingCvId = ref(null)
    const deletingCvData = ref(null)
    
    // Track which CV is being downloaded for loading states
    const downloadingCvId = ref(null)

    // Email confirmation state
    const showConfirmationModal = ref(false)
    const confirmationError = ref(null)
    const confirmationSuccess = ref(false)
    const isResendingConfirmation = ref(false)

    let mediaQuery = null

    // CSRF token helper
    const getCSRFToken = () => {
      const meta = document.querySelector('meta[name="csrf-token"]')
      return meta ? meta.getAttribute('content') : null
    }

    // Format date helper
    const formatDate = (dateString) => {
      const date = new Date(dateString)
      const now = new Date()
      const diffMs = now - date
      const diffDays = Math.floor(diffMs / (1000 * 60 * 60 * 24))
      
      if (diffDays === 0) {
        return 'today'
      } else if (diffDays === 1) {
        return 'yesterday'
      } else if (diffDays < 7) {
        return `${diffDays} days ago`
      } else {
        return date.toLocaleDateString()
      }
    }

    // Format status helper
    const formatStatus = (status) => {
      switch (status) {
        case 'draft': return 'Draft'
        case 'published': return 'Published'
        case 'archived': return 'Archived'
        default: return status
      }
    }

    // Get status CSS class
    const getStatusClass = (status) => {
      switch (status) {
        case 'draft': return 'bg-status-pending'
        case 'published': return 'bg-status-active'
        case 'archived': return 'bg-status-archived'
        default: return 'bg-status-inactive'
      }
    }

    // Fetch dashboard data
    const fetchDashboardData = async () => {
      try {
        isLoading.value = true
        error.value = null

        const response = await fetch('/api/users/dashboard', {
          headers: {
            'Accept': 'application/json'
          }
        })

        if (!response.ok) {
          throw new Error(`HTTP ${response.status}`)
        }

        const data = await response.json()
        
        if (data.success) {
          userName.value = data.user.full_name
          userEmail.value = data.user.email // Store the user email
          totalCvs.value = data.total_cvs
          cvGroups.value = data.cv_groups

          // Check if email confirmation is required
          if (data.user.email_confirmed === false) {
            showConfirmationModal.value = true
          }
        } else {
          throw new Error(data.message || 'Failed to load dashboard')
        }

      } catch (err) {
        console.error('Dashboard fetch error:', err)
        error.value = err.message
      } finally {
        isLoading.value = false
      }
    }

    // Handle logout
    const handleLogout = async () => {
      try {
        const response = await fetch('/api/users/signout', {
          method: 'DELETE',
          headers: {
            'X-CSRF-Token': getCSRFToken(),
            'Accept': 'application/json'
          }
        })

        if (response.ok) {
          router.push('/')
        }
      } catch (error) {
        console.error('Error during logout:', error)
      }
    }

    // Navigation actions
    const createNewCv = () => {
      router.push('/cv-creation-wizard')
    }


    const editCv = (cvId) => {
      router.push(`/cv-creator/${cvId}`)
    }

    // Open metadata edit modal
    const openEditModal = (cvId) => {
      editingCvId.value = cvId
      isEditModalOpen.value = true
    }

    // Close metadata edit modal
    const closeEditModal = () => {
      isEditModalOpen.value = false
      editingCvId.value = null
    }

    // Handle CV metadata update
    const handleCvUpdated = async (updatedCv) => {
      // Refresh the dashboard data to show updated metadata
      await fetchDashboardData()
    }

    // Open CV duplicate modal
    const openDuplicateModal = (cvId) => {
      duplicatingCvId.value = cvId
      isDuplicateModalOpen.value = true
    }

    // Close CV duplicate modal
    const closeDuplicateModal = () => {
      isDuplicateModalOpen.value = false
      duplicatingCvId.value = null
    }

    // Handle CV duplication
    const handleCvDuplicated = async (newCv) => {
      // Close the modal
      closeDuplicateModal()
      
      // Refresh the dashboard data to show the new CV
      await fetchDashboardData()

      // Navigate to the new CV's edit page to continue customizing it
      router.push(`/cv-creator/${newCv.id}`)
    }

    // Open CV delete confirm modal
    const openDeleteConfirmModal = (cv) => {
      deletingCvId.value = cv.id
      deletingCvData.value = cv
      isDeleteConfirmModalOpen.value = true
    }

    // Close CV delete confirm modal
    const closeDeleteConfirmModal = () => {
      isDeleteConfirmModalOpen.value = false
      deletingCvId.value = null
      deletingCvData.value = null
    }

    // Handle CV deletion
    const handleCvDeleted = async (cvId) => {
      const idToDelete = cvId || deletingCvId.value
      closeDeleteConfirmModal()

      try {
        const response = await fetch(`/api/cvs/${idToDelete}`, {
          method: 'DELETE',
          headers: {
            'X-CSRF-Token': getCSRFToken(),
            'Accept': 'application/json'
          }
        })

        if (response.ok) {
          // Refresh the dashboard data
          await fetchDashboardData()
        } else {
          throw new Error('Failed to delete CV')
        }
      } catch (error) {
        console.error('Error deleting CV:', error)
        alert('Failed to delete CV. Please try again.')
      }
    }

    const downloadCv = async (cvId) => {
      try {
        downloadingCvId.value = cvId

        // Directly download the CV file
        await downloadCvDirectly(cvId)

      } catch (error) {
        console.error('Error downloading CV:', error)
      } finally {
        downloadingCvId.value = null
      }
    }

    // Resend confirmation email
    const resendConfirmationEmail = async () => {
      try {
        isResendingConfirmation.value = true
        confirmationError.value = null
        confirmationSuccess.value = false

        const response = await fetch('/api/users/resend_confirmation', {
          method: 'POST',
          headers: {
            'X-CSRF-Token': getCSRFToken(),
            'Accept': 'application/json'
          }
        })

        if (!response.ok) {
          throw new Error('Failed to resend confirmation email')
        }

        confirmationSuccess.value = true

      } catch (error) {
        console.error('Error resending confirmation email:', error)
        confirmationError.value = error.message
      } finally {
        isResendingConfirmation.value = false
      }
    }

    onMounted(async () => {
      // Set up dark mode
      mediaQuery = window.matchMedia('(prefers-color-scheme: dark)')
      isDarkMode.value = mediaQuery.matches
      
      mediaQuery.addEventListener('change', (e) => {
        isDarkMode.value = e.matches
      })

      // Fetch dashboard data
      await fetchDashboardData()
    })

    return {
      isDarkMode,
      isLoading,
      error,
      userName,
      userEmail, // Expose the userEmail property
      totalCvs,
      cvGroups,
      isEditModalOpen,
      editingCvId,
      isDuplicateModalOpen,
      duplicatingCvId,
      isDeleteConfirmModalOpen,
      deletingCvId,
      deletingCvData,
      downloadingCvId, // Add this missing property
      showConfirmationModal,
      confirmationError,
      confirmationSuccess,
      isResendingConfirmation,
      formatDate,
      fetchDashboardData,
      handleLogout,
      createNewCv,
      editCv,
      openEditModal,
      closeEditModal,
      handleCvUpdated,
      openDuplicateModal,
      closeDuplicateModal,
      handleCvDuplicated,
      openDeleteConfirmModal,
      closeDeleteConfirmModal,
      handleCvDeleted,
      downloadCv,
      resendConfirmationEmail,
      logoImage,
      formatStatus,
      getStatusClass,
      isDownloading // Expose the downloading state
    }
  }
}
</script>

<style scoped>
</style>