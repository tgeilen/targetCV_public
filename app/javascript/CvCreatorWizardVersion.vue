<template>
  <div class="page-container" :class="{ 'dark': isDarkMode }">
    <!-- Header -->
    <CvHeader 
      :is-authenticated="isAuthenticated" 
      :current-user="currentUser"
      @logout="handleLogout"
    >
      <template #actions>
        <button @click="showClearModal" class="btn-clear">
          Clear All
        </button>
        <!-- Show Save Draft button only for authenticated users -->
        <button v-if="isAuthenticated" @click="handleSaveDraft" class="btn-secondary" :disabled="isFormEmpty">
          Save Draft
        </button>
        <button @click="handleDownload" class="btn-primary" :disabled="isPdfGenerating || isFormEmpty">
          <span v-if="isPdfGenerating" class="flex items-center">
            <svg class="inline w-4 h-4 mr-2 animate-spin" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            Generating...
          </span>
          <span v-else class="flex items-center">
            <svg class="inline w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
            </svg>
            Download CV
          </span>
        </button>
      </template>
    </CvHeader>

    <!-- Success/Error Messages -->
    <div v-if="successMessage" class="bg-green-100 border border-green-400 text-green-700 px-4 py-3 rounded mb-4 mx-4">
      {{ successMessage }}
    </div>
    <div v-if="downloadError" class="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4 mx-4">
      {{ downloadError }}
    </div>
    <div v-if="saveError" class="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4 mx-4">
      {{ saveError }}
    </div>

    <!-- Clear All Confirmation Modal -->
    <div v-if="showClearConfirmModal" class="modal-overlay" @click="hideClearModal">
      <div class="modal-content" @click.stop>
        <div class="modal-header">
          <h3 class="modal-title">Clear All Information</h3>
          <button @click="hideClearModal" class="modal-close">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
            </svg>
          </button>
        </div>
        <div class="modal-body">
          <div class="modal-icon">
            <svg class="w-12 h-12 text-red-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z"></path>
            </svg>
          </div>
          <p class="modal-message">
            Are you sure you want to clear all information? This will remove all personal information, education, experience, and activities data.
          </p>
          <p class="modal-warning">
            <strong>This action cannot be undone.</strong>
          </p>
        </div>
        <div class="modal-footer">
          <button @click="hideClearModal" class="btn-cancel">
            Cancel
          </button>
          <button @click="confirmClearAll" class="btn-danger">
            Clear All Data
          </button>
        </div>
      </div>
    </div>

    <!-- Download Modal for non-authenticated users -->
    <DownloadModal
      v-if="!isAuthenticated"
      :is-open="showDownloadModal"
      :cv-data="getCvData()"
      @close="hideDownloadModal"
      @download="handleActualDownload"
      @signup-success="handleSignupSuccess"
    />

    <!-- Save Draft Modal for authenticated users -->
    <SaveDraftModal
      v-if="isAuthenticated"
      :is-open="showSaveDraftModal"
      :cv-data="getCvData()"
      @close="hideSaveDraftModal"
      @save="handleActualSaveDraft"
      @signup-success="handleSignupSuccess"
    />

    <!-- Main Content -->
    <main class="main-content">
      <div class="two-column-layout">
        <!-- Form Section -->
        <div class="form-section">
          <div class="form-container">
            <!-- Personal Information -->
            <PersonalInfoForm v-model="personalInfo" />
            
            <!-- Education -->
            <EducationForm v-model="educationList" />
            
            <!-- Experience -->
            <ExperienceForm v-model="experienceList" />
            
            <!-- Activities -->
            <ActivitiesForm v-model="activitiesList" />
          </div>
        </div>

        <!-- Preview Section -->
        <div class="preview-section">
          <div class="preview-container">
            <div class="preview-content">
              <LatexPreview :cv-data="getCvData()" />
            </div>
          </div>
        </div>
      </div>
    </main>
  </div>
</template>

<script>
import { ref, onMounted, computed, watch } from 'vue'
import { useCvData } from '../composables/useCvData.js'
import { useAuth } from '../composables/useAuth.js'
import { useCvActions } from '../composables/useCvActions.js'
import { useDarkMode } from '../composables/useDarkMode.js'

// Components
import CvHeader from './CvHeader.vue'
import PersonalInfoForm from './forms/PersonalInfoForm.vue'
import EducationForm from './forms/EducationForm.vue'
import ExperienceForm from './forms/ExperienceForm.vue'
import ActivitiesForm from './forms/ActivitiesForm.vue'
import LatexPreview from './LatexPreview.vue'
import DownloadModal from './modals/DownloadModal.vue'
import SaveDraftModal from './modals/SaveDraftModal.vue'

export default {
  name: 'CvCreatorWizardVersion',
  components: {
    CvHeader,
    PersonalInfoForm,
    EducationForm,
    ExperienceForm,
    ActivitiesForm,
    LatexPreview,
    DownloadModal,
    SaveDraftModal
  },
  props: {
    // Accept initial data from wizard
    initialData: {
      type: Object,
      default: null
    },
    // Whether to show modals or handle actions directly
    directMode: {
      type: Boolean,
      default: false
    }
  },
  emits: ['cv-downloaded', 'draft-saved', 'data-cleared'],
  setup(props, { emit }) {
    // Composables
    const { isDarkMode } = useDarkMode()
    const { isAuthenticated, currentUser, checkAuthStatus, handleLogout } = useAuth()
    const { 
      personalInfo, 
      educationList, 
      experienceList, 
      activitiesList,
      isFormEmpty,
      getCvData,
      getCvDataForBackend,
      setCvData,
      clearCvData
    } = useCvData(props.initialData)
    const { 
      isPdfGenerating, 
      downloadError, 
      saveError, 
      downloadPdf, 
      saveDraft, 
      clearErrors 
    } = useCvActions()

    // Local state
    const showClearConfirmModal = ref(false)
    const showDownloadModal = ref(false)
    const showSaveDraftModal = ref(false)
    const successMessage = ref('')

    // Initialize component
    onMounted(async () => {
      await checkAuthStatus()
      
      // If we have initial data from wizard, set it
      if (props.initialData) {
        setCvData(props.initialData)
      }
    })

    // Watch for changes in initial data (if wizard data updates)
    watch(() => props.initialData, (newData) => {
      if (newData) {
        setCvData(newData)
      }
    }, { deep: true })

    // Clear success/error messages after timeout
    const clearMessages = () => {
      setTimeout(() => {
        successMessage.value = ''
        clearErrors()
      }, 5000)
    }

    // Clear modal handlers
    const showClearModal = () => {
      showClearConfirmModal.value = true
    }

    const hideClearModal = () => {
      showClearConfirmModal.value = false
    }

    const confirmClearAll = () => {
      clearCvData()
      hideClearModal()
      successMessage.value = 'All data has been cleared.'
      clearMessages()
      emit('data-cleared')
    }

    // Download handlers
    const handleDownload = () => {
      if (isAuthenticated.value || props.directMode) {
        // For logged-in users or direct mode, download immediately
        handleActualDownload()
      } else {
        // For non-logged-in users, show download modal
        showDownloadModal.value = true
      }
    }

    const handleActualDownload = async (filename = null) => {
      const cvData = getCvDataForBackend()
      const result = await downloadPdf(cvData, filename)
      
      if (result.success) {
        successMessage.value = 'CV downloaded successfully!'
        hideDownloadModal()
        emit('cv-downloaded', { success: true, filename })
      } else {
        // Error is already set in downloadError by the composable
        emit('cv-downloaded', { success: false, error: result.error })
      }
      clearMessages()
    }

    const hideDownloadModal = () => {
      showDownloadModal.value = false
    }

    const handleSignupSuccess = () => {
      // Refresh auth status after successful signup
      checkAuthStatus()
      hideDownloadModal()
    }

    // Save draft handlers
    const handleSaveDraft = () => {
      if (props.directMode) {
        // In direct mode, save with default name
        handleActualSaveDraft()
      } else {
        // Show save draft modal
        showSaveDraftModal.value = true
      }
    }

    const handleActualSaveDraft = async (draftName = null) => {
      const cvData = getCvDataForBackend()
      const result = await saveDraft(cvData, draftName)
      
      if (result.success) {
        successMessage.value = 'Draft saved successfully!'
        hideSaveDraftModal()
        emit('draft-saved', { success: true, data: result.data })
      } else {
        // Error is already set in saveError by the composable
        emit('draft-saved', { success: false, error: result.error })
      }
      clearMessages()
    }

    const hideSaveDraftModal = () => {
      showSaveDraftModal.value = false
    }

    return {
      // Dark mode
      isDarkMode,
      
      // Auth
      isAuthenticated,
      currentUser,
      handleLogout,
      
      // CV data
      personalInfo,
      educationList,
      experienceList,
      activitiesList,
      isFormEmpty,
      getCvData,
      
      // Actions
      isPdfGenerating,
      downloadError,
      saveError,
      successMessage,
      
      // Modal states
      showClearConfirmModal,
      showDownloadModal,
      showSaveDraftModal,
      
      // Handlers
      showClearModal,
      hideClearModal,
      confirmClearAll,
      handleDownload,
      handleActualDownload,
      hideDownloadModal,
      handleSignupSuccess,
      handleSaveDraft,
      handleActualSaveDraft,
      hideSaveDraftModal
    }
  }
}
</script>