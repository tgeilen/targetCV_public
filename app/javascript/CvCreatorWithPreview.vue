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
          <!-- Mobile: Show only icon -->
          <svg class="w-5 h-5 sm:hidden" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path>
          </svg>
          <!-- Desktop: Show text -->
          <span class="hidden sm:inline">Clear All</span>
        </button>
        <!-- Show Save Draft button for all users -->
        <button @click="handleSaveDraft" class="btn-secondary" :disabled="isFormEmpty || isSaving">
          <span v-if="isSaving" class="flex items-center">
            <svg class="inline w-4 h-4 mr-2 animate-spin" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            <!-- Mobile: Shorter text -->
            <span class="sm:hidden">Saving...</span>
            <!-- Desktop: Full text -->
            <span class="hidden sm:inline">Saving...</span>
          </span>
          <span v-else class="flex items-center">
            <!-- Mobile: Show only icon -->
            <svg class="w-5 h-5 sm:hidden" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7H5a2 2 0 00-2 2v9a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2h-3m-1 4l-3 3m0 0l-3-3m3 3V4"></path>
            </svg>
            <!-- Desktop: Show text -->
            <span class="hidden sm:inline">Save Draft</span>
          </span>
        </button>
        <!-- Show Download CV button for all users -->
        <!-- For authenticated users: Use context menu with references support -->
        <CvDownloadContextMenu
          v-if="isAuthenticated"
          :is-pdf-generating="isPdfGenerating"
          :is-form-empty="isFormEmpty"
          :is-authenticated="isAuthenticated"
          :cv-id="getCurrentCvId()"
          :has-references="hasReferences"
          :references-info="referencesInfo"
          @download-cv-only="handleCvOnlyDownload"
          @download-cv-with-references="handleCvWithReferencesDownload"
        />
        
        <!-- For non-authenticated users: Simple download button that shows modal -->
        <button 
          v-else
          type="button" 
          @click="handleDownload"
          class="btn-primary"
          :disabled="isPdfGenerating || isFormEmpty"
        >
          <span v-if="isPdfGenerating" class="flex items-center">
            <svg class="inline w-4 h-4 mr-2 animate-spin" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            <!-- Mobile: Show only icon -->
            <svg class="w-5 h-5 sm:hidden" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
            </svg>
            <!-- Desktop: Show text -->
            <span class="hidden sm:inline">Generating...</span>
          </span>
          <span v-else class="flex items-center">
            <!-- Mobile: Show only icon -->
            <svg class="w-5 h-5 sm:hidden" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
            </svg>
            <!-- Desktop: Show icon + text -->
            <span class="hidden sm:flex sm:items-center">
              <svg class="inline w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
              </svg>
              Download CV
            </span>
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
      v-if="!isAuthenticated && showDownloadModal"
      :is-open="showDownloadModal"
      :cv-data="getCvData()"
      @close="hideDownloadModal"
      @download="handleActualDownload"
      @signup-success="handleSignupSuccess"
    />

    <!-- Save Draft Modal for non-authenticated users -->
    <SaveDraftModal
      v-if="!isAuthenticated && showSaveDraftModal"
      :is-open="showSaveDraftModal"
      :cv-data="getCvData()"
      @close="hideSaveDraftModal"
      @save="handleActualSaveDraft"
      @signup-success="handleSignupSuccess"
    />

    <!-- Main Content with Side-by-Side Layout -->
    <main class="cv-creator-main relative">
      <div class="cv-creator-layout">
        <!-- Left Side: Live Preview -->
        <div class="preview-column">
          <div class="preview-panel">
    
            <div class="preview-content">
              <div 
                v-if="isPreviewLoading" 
                class="preview-loading"
              >
                <div class="loading-spinner"></div>
                <p>Generating preview...</p>
              </div>
              
              <div 
                v-else-if="previewError" 
                class="preview-error"
              >
                <svg class="w-8 h-8 text-red-500 mb-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                </svg>
                <p class="text-red-600">{{ previewError }}</p>
                <button @click="refreshPreview" class="btn-retry">Try Again</button>
              </div>
              
              <div
                v-else-if="isFormEmpty"
                class="preview-placeholder"
              >
                <div class="placeholder-icon">
                  <svg class="w-16 h-16 text-gray-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
                  </svg>
                </div>
                <h3 class="placeholder-title">Live Preview</h3>
                <p class="placeholder-text">Your CV will appear here as you fill out the form</p>
                <p class="placeholder-subtext">Start by entering your personal information to see the preview</p>
                <div class="placeholder-tip">
                  <div class="tip-content">
                    <div class="tip-text">
                      <svg class="w-4 h-4 inline mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                      </svg>
                      <span>Want to see an example?</span>
                    </div>
                    <button @click="loadSampleData" class="btn-sample-inline">Add Sample Data</button>
                  </div>
                </div>
              </div>
              
              <template v-else>
                <!-- Live Preview Mode -->
                <ClientSidePreview
                  v-if="!isPdfPreviewMode"
                  :cv-data="getCvData()"
                  ref="previewContainer"
                />
                
                <!-- PDF Preview Mode -->
                <PdfOnlyPreview
                  v-else
                  :cv-data="getCvData()"
                  ref="previewContainer"
                  @page-count-changed="handlePageCountChange"
                />
              </template>
            </div>
            <div class="preview-info">
              <div class="preview-info-content">
                <p class="preview-disclaimer">
                  {{ isPdfPreviewMode ? 'PDF Mode: This shows the exact final PDF formatting with correct line & page breaks.' : 'Live Mode: Final formatting may slightly vary. Switch to PDF Preview mode to see final PDF.' }}
                </p>
                <div class="preview-mode-toggle">
                  <span class="toggle-label">Live</span>
                  <label class="toggle-switch">
                    <input 
                      type="checkbox" 
                      v-model="isPdfPreviewMode"
                      @change="handlePreviewModeToggle"
                    >
                    <span class="toggle-slider"></span>
                  </label>
                  <span class="toggle-label">PDF</span>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- Right Side: Form -->
        <div class="form-panel">
          <div class="section-container-form">
            <div class="max-w-4xl mx-auto pb-0 mb-2">
              <form @submit.prevent="generateCV" class="cv-form">
                <!-- Personal Information Component -->
                <PersonalInfoForm 
                  :personal-info="personalInfo"
                  @update:personal-info="personalInfo = $event"
                  @field-changed="debouncedUpdatePreview"
                />

                <!-- Education Component -->
                <EducationForm 
                  :education-list="educationList"
                  :is-authenticated="isAuthenticated"
                  @update:education-list="educationList = $event"
                  @field-changed="debouncedUpdatePreview"
                  @scroll-to-new="scrollToNewEntry"
                  @reference-documents-changed="refreshReferencesInfo"
                />

                <!-- Experience Component -->
                <ExperienceForm 
                  :experience-list="experienceList"
                  :is-authenticated="isAuthenticated"
                  @update:experience-list="experienceList = $event"
                  @field-changed="debouncedUpdatePreview"
                  @scroll-to-new="scrollToNewEntry"
                  @reference-documents-changed="refreshReferencesInfo"
                />

                <!-- Activities Component -->
                <ActivitiesForm 
                  :activities-list="activitiesList"
                  :is-authenticated="isAuthenticated"
                  @update:activities-list="activitiesList = $event"
                  @field-changed="debouncedUpdatePreview"
                  @scroll-to-new="scrollToNewEntry"
                  @reference-documents-changed="refreshReferencesInfo"
                />

                <!-- Skills Component -->
                <SkillCategoriesForm
                  v-if="isAuthenticated"
                  :skill-categories="skillCategories"
                  :is-authenticated="isAuthenticated"
                  @update:skill-categories="skillCategories = $event"
                  @field-changed="debouncedUpdatePreview"
                />
              </form>
            </div>
          </div>
        </div>
      </div>
    </main>
  </div>
</template>

<script>
import { ref, onMounted, nextTick, watch } from 'vue'
import { useCvData } from './composables/useCvData.js'
import { useAuth } from './composables/useAuth.js'
import { useCvActions } from './composables/useCvActions.js'
import { useCvPreview } from './composables/useCvPreview.js'
import { useCvLoader } from './composables/useCvLoader.js'
import { useDarkMode } from './composables/useDarkMode.js'
import { useCvWithReferences } from './composables/useCvWithReferences.js'

// Services
import { PdfService } from './services/PdfService.js'
import { ApiService } from './services/ApiService.js'
import { CV_CONFIG } from './config/cvConfig.js'

// Components
import CvHeader from './components/CvHeader.vue'
import PersonalInfoForm from './components/PersonalInfoForm.vue'
import EducationForm from './components/EducationForm.vue'
import ExperienceForm from './components/ExperienceForm.vue'
import ActivitiesForm from './components/ActivitiesForm.vue'
import SkillCategoriesForm from './components/SkillCategoriesForm.vue'
import ClientSidePreview from './components/ClientSidePreview.vue'
import DownloadModal from './components/DownloadModal.vue'
import SaveDraftModal from './components/SaveDraftModal.vue'
import PdfOnlyPreview from './components/PdfOnlyPreview.vue'
import CvDownloadContextMenu from './components/CvDownloadContextMenu.vue'

// Styles
import './cvCreator.css'

export default {
  name: 'CvCreatorWithPreview',
  components: {
    CvHeader,
    PersonalInfoForm,
    EducationForm,
    ExperienceForm,
    ActivitiesForm,
    SkillCategoriesForm,
    ClientSidePreview,
    DownloadModal,
    SaveDraftModal,
    PdfOnlyPreview,
    CvDownloadContextMenu
  },
  props: {
    // Accept initial data from wizard or other sources
    initialData: {
      type: Object,
      default: null
    },
    // CV ID to load from backend
    cvId: {
      type: [String, Number],
      default: null
    },
    // Whether to use client-side preview
    useClientPreview: {
      type: Boolean,
      default: true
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
      skillCategories,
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
    const {
      isLoading: isCvLoading,
      loadError,
      loadCvById
    } = useCvLoader()
    const {
      isPreviewLoading,
      previewError,
      previewHtml,
      generatePreview,
      refreshPreview
    } = useCvPreview()
    const {
      isCheckingReferences,
      isGeneratingWithReferences,
      referencesError,
      checkCvReferences,
      generateCvWithReferences,
      clearReferencesError
    } = useCvWithReferences()

    // Local state
    const showClearConfirmModal = ref(false)
    const showDownloadModal = ref(false)
    const showSaveDraftModal = ref(false)
    const successMessage = ref('')
    const previewContainer = ref(null)
    const useClientSidePreview = ref(props.useClientPreview)
    const isSaving = ref(false)
    const isPdfPreviewMode = ref(false)
    
    // References state
    const hasReferences = ref(false)
    const referencesInfo = ref(null)

    // Auto-save configuration for non-authenticated users using centralized config
    const AUTO_SAVE_INTERVAL = CV_CONFIG.autoSave.interval
    const EXPIRY_TIME = CV_CONFIG.autoSave.expiryTime
    const STORAGE_KEY = CV_CONFIG.autoSave.storageKey
    let autoSaveTimer = null

    // Get configuration from window object (set by Rails view)
    const getConfigFromWindow = () => {
      if (typeof window !== 'undefined' && window.cvCreatorConfig) {
        return {
          cvId: window.cvCreatorConfig.cvId || props.cvId,
          showSample: window.cvCreatorConfig.showSample || false,
          wizardMode: window.cvCreatorConfig.wizardMode || false,
          mode: window.cvCreatorConfig.mode || 'new'
        }
      }
      return {
        cvId: props.cvId,
        showSample: false,
        wizardMode: false,
        mode: 'new'
      }
    }

    // Initialize component
    onMounted(async () => {
      const config = getConfigFromWindow()
      
      console.log('🚀 CvCreatorWithPreview mounted with config:', {
        ...config,
        initialData: props.initialData,
        useClientPreview: props.useClientPreview,
        directMode: props.directMode
      })
      
      await checkAuthStatus()
      
      // Priority order for data loading:
      // 1. CV ID from config/props (highest priority - from master data creation or edit)
      // 2. Sample data mode
      // 3. Wizard mode with initial data
      // 4. Auto-saved data for non-authenticated users
      
      if (config.cvId) {
        // Load CV data from backend using the provided ID
        console.log('🔄 Loading CV data from backend, ID:', config.cvId)
        const cvData = await loadCvById(config.cvId)
        if (cvData) {
          setCvData(cvData)
          console.log('✅ CV data loaded successfully:', cvData)
        } else if (loadError.value) {
          console.error('❌ Failed to load CV data:', loadError.value)
          successMessage.value = `Error loading CV: ${loadError.value}`
          clearMessages()
        }
      } else if (config.showSample) {
        // Load sample data if requested
        console.log('🎯 Loading sample data')
        loadSampleData()
      } else if (config.wizardMode && props.initialData) {
        // Use wizard data if in wizard mode and data is provided
        setCvData(props.initialData)
        console.log('🧙 Using wizard data:', props.initialData)
      } else if (props.initialData) {
        // Use initial data if provided
        setCvData(props.initialData)
        console.log('📝 Using initial data:', props.initialData)
      } else if (!isAuthenticated.value) {
        // For non-authenticated users, try to load from localStorage
        const loaded = loadFromLocalStorage()
        if (loaded) {
          console.log('💾 Loaded data from localStorage')
        }
        startAutoSave()
      }
      
      // Generate initial preview after data is loaded
      await nextTick()
      console.log('🎨 Generating initial preview with data:', getCvData())
      generatePreview(getCvData())
    })

    // Watch for changes in CV ID (if route changes)
    watch(() => {
      const config = getConfigFromWindow()
      return config.cvId
    }, async (newCvId) => {
      if (newCvId) {
        console.log('🔄 CV ID changed, loading new data:', newCvId)
        const cvData = await loadCvById(newCvId)
        if (cvData) {
          setCvData(cvData)
          generatePreview(getCvData())
        }
      }
    })

    // Watch for changes in initial data (if wizard data updates)
    watch(() => props.initialData, (newData) => {
      const config = getConfigFromWindow()
      if (newData && !config.cvId) { // Only use wizard data if no CV ID is provided
        setCvData(newData)
        generatePreview(getCvData())
      }
    }, { deep: true })

    // Auto-save for non-authenticated users
    const saveToLocalStorage = () => {
      if (isAuthenticated.value) return // Don't auto-save for authenticated users
      
      try {
        const cvData = {
          ...getCvData(),
          timestamp: Date.now()
        }
        localStorage.setItem(STORAGE_KEY, JSON.stringify(cvData))
      } catch (error) {
        console.error('Failed to save to localStorage:', error)
      }
    }

    const loadFromLocalStorage = () => {
      try {
        const savedData = localStorage.getItem(STORAGE_KEY)
        if (!savedData) return false

        const parsedData = JSON.parse(savedData)
        const now = Date.now()
        const timeDiff = now - (parsedData.timestamp || 0)

        if (timeDiff > EXPIRY_TIME) {
          localStorage.removeItem(STORAGE_KEY)
          return false
        }

        setCvData(parsedData)
        return true
      } catch (error) {
        console.error('Failed to load from localStorage:', error)
        localStorage.removeItem(STORAGE_KEY)
        return false
      }
    }

    const startAutoSave = () => {
      if (autoSaveTimer) clearInterval(autoSaveTimer)
      
      autoSaveTimer = setInterval(() => {
        if (!isFormEmpty.value) {
          saveToLocalStorage()
        }
      }, AUTO_SAVE_INTERVAL)
    }

    const stopAutoSave = () => {
      if (autoSaveTimer) {
        clearInterval(autoSaveTimer)
        autoSaveTimer = null
      }
    }

    // Clear success/error messages after timeout
    const clearMessages = () => {
      setTimeout(() => {
        successMessage.value = ''
        clearErrors()
      }, 5000)
    }

    // Preview update with debouncing
    let debounceTimer = null
    const debouncedUpdatePreview = () => {
      clearTimeout(debounceTimer)
      debounceTimer = setTimeout(() => {
        generatePreview(getCvData())
        
        // Auto-save for non-authenticated users
        if (!isAuthenticated.value && !isFormEmpty.value) {
          saveToLocalStorage()
        }
      }, 300)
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
      generatePreview(getCvData())
      emit('data-cleared')
    }

    // Download handlers - simplified using services
    const handleDownload = () => {
      if (isAuthenticated.value || props.directMode) {
        handleActualDownload()
      } else {
        showDownloadModal.value = true
      }
    }

    const handleActualDownload = async (filename = null) => {
      try {
        isPdfGenerating.value = true

        const userName = personalInfo.value.fullName || 'CV'
        const finalFilename = filename || PdfService.generateFilename(userName)

        // Save CV to database for authenticated users
        if (isAuthenticated.value) {
          await saveCurrentCvToDatabase('published')
        }

        // Generate PDF using the service
        const element = await getPreviewElement()
        await PdfService.generateFromElement(element, finalFilename)
        
        hideDownloadModal()
        emit('cv-downloaded', { success: true, filename: finalFilename })
        
      } catch (error) {
        console.error('Error generating PDF:', error)
        emit('cv-downloaded', { success: false, error: error.message })
      } finally {
        isPdfGenerating.value = false
        clearMessages()
      }
    }

    // Helper function to save CV to database
    const saveCurrentCvToDatabase = async (status = 'draft') => {
      try {
        const cvData = getCvDataForBackend()
        const config = getConfigFromWindow()
        
        const result = await ApiService.saveCv(cvData, config.cvId, status)
        
        // Update config with new CV ID if this was a new CV
        if (!config.cvId && result.cv?.id) {
          if (typeof window !== 'undefined' && window.cvCreatorConfig) {
            window.cvCreatorConfig.cvId = result.cv.id
          }
        }
        
        return result
      } catch (error) {
        console.warn('Failed to save CV to database:', error)
        throw error
      }
    }

    // Helper function to get the appropriate preview element
    const getPreviewElement = async () => {
      if (isPdfPreviewMode.value) {
        // Create temporary element for PDF mode
        const { element, cleanup } = await PdfService.createTemporaryPreviewElement(getCvData)
        
        // Note: In a real implementation, you'd want to handle cleanup properly
        // For now, cleanup happens automatically when the function completes
        setTimeout(cleanup, 100) // Cleanup after a short delay
        
        return element
      } else {
        // Use existing preview container
        if (!previewContainer.value) {
          throw new Error('Please wait for the preview to load before generating PDF.')
        }
        
        const element = previewContainer.value.$el || previewContainer.value
        return element
      }
    }

    // Save draft handlers - simplified using services
    const handleSaveDraft = async () => {
      if (isAuthenticated.value) {
        await saveAuthenticatedUserDraft()
      } else {
        handleUnauthenticatedUserDraft()
      }
    }

    const saveAuthenticatedUserDraft = async () => {
      isSaving.value = true
      try {
        const result = await saveCurrentCvToDatabase('draft')
        const config = getConfigFromWindow()
        
        successMessage.value = config.cvId ? 'CV updated successfully!' : 'CV saved successfully!'
        emit('draft-saved', { success: true, data: result })
        
      } catch (error) {
        console.error('Save error:', error)
        emit('draft-saved', { success: false, error: error.message })
      } finally {
        isSaving.value = false
        clearMessages()
      }
    }

    const handleUnauthenticatedUserDraft = () => {
      if (props.directMode) {
        handleActualSaveDraft()
      } else {
        showSaveDraftModal.value = true
      }
    }

    const handleActualSaveDraft = async (draftName = null) => {
      try {
        const cvData = getCvDataForBackend()
        const result = await ApiService.saveDraft(cvData, draftName)
        
        successMessage.value = 'Draft saved successfully!'
        hideSaveDraftModal()
        emit('draft-saved', { success: true, data: result })
        
      } catch (error) {
        emit('draft-saved', { success: false, error: error.message })
      } finally {
        clearMessages()
      }
    }

    const hideSaveDraftModal = () => {
      showSaveDraftModal.value = false
    }

    const hideDownloadModal = () => {
      showDownloadModal.value = false
    }

    const handleSignupSuccess = () => {
      checkAuthStatus()
      hideDownloadModal()
      hideSaveDraftModal()
      stopAutoSave()
    }

    // Sample data loader
    const loadSampleData = () => {
      const sampleData = {
        personalInfo: {
          fullName: 'Maximilian Weber',
          email: 'maximilian.weber@email.com',
          phone: '+49 (30) 123-4567',
          location: 'Frankfurt am Main, Germany'
        },
        educationList: [{
          institution: 'London School of Economics',
          location: 'London, United Kingdom',
          startMonth: '9',
          startYear: '2022',
          endMonth: '6',
          endYear: '2024',
          programName: 'Finance',
          programType: 'Master of Science',
          gpa: 'Distinction',
          bulletPoints: [
            'Graduated with Distinction (top 10% of class), Dean\'s List',
            'Relevant Coursework: Corporate Finance, Private Equity, Investment Banking, M&A Strategy',
            'President of German-speaking Finance Society, organized career events with 150+ attendees'
          ],
          isCurrent: false
        }, {
          institution: 'Universität Mannheim',
          location: 'Mannheim, Germany',
          startMonth: '9',
          startYear: '2019',
          endMonth: '6',
          endYear: '2022',
          programName: 'Business Administration',
          programType: 'Bachelor of Science',
          gpa: '1.2 (Top 5%)',
          bulletPoints: [
            'Magna Cum Laude (1.2 GPA), top 5% of class',
            'Relevant Coursework: Financial Markets, Corporate Finance, Strategic Management, Business Analytics',
            'Captain of University Rowing Team, led team to German University Championship'
          ],
          isCurrent: false
        }],
        experienceList: [{
          jobTitle: 'Summer Analyst',
          company: 'Goldman Sachs',
          startMonth: '6',
          startYear: '2023',
          endMonth: '8',
          endYear: '2023',
          location: 'Frankfurt am Main, Germany',
          companyDescription: 'Leading global investment banking & management firm',
          bulletPoints: [
            'Executed M&A transactions totaling €1.8B+ across German DAX companies and European mid-market',
            'Built comprehensive financial models (DCF, LBO, trading comps) for DACH region transactions',
            'Conducted due diligence on German automotive and industrial sectors, identifying €200M+ synergies',
            'Prepared pitch materials in German and English for executive presentations to DAX 30 companies'
          ],
          isCurrent: false
        }, {
          jobTitle: 'Investment Banking Intern',
          company: 'Deutsche Bank',
          startMonth: '7',
          startYear: '2022',
          endMonth: '9',
          endYear: '2022',
          location: 'Frankfurt am Main, Germany',
          companyDescription: 'Germany\'s leading bank and major global investment bank',
          bulletPoints: [
            'Supported €500M+ IPO process for German technology company, coordinating with BaFin regulations',
            'Analyzed European market opportunities for debt capital markets across DACH region',
            'Conducted industry research on German Mittelstand companies for strategic advisory mandates',
            'Presented findings to Managing Directors, securing approval for €50M credit facility expansion'
          ],
          isCurrent: false
        }],
        activitiesList: [{
          organization: 'Finance Forward Magazine',
          role: 'Contributing Author',
          startMonth: '1',
          startYear: '2023',
          endMonth: '12',
          endYear: '2023',
          bulletPoints: [
            'Published 4 articles on German private equity trends and ESG regulations in EU markets',
            'Interviewed executives from Rocket Internet, SAP Ventures, and EQT Partners',
            'Recognized as "Rising Voice in German Finance" by Handelsblatt',
          ],
          isCurrent: false
        }, {
          organization: 'Deutsche Stiftung für Talente',
          role: 'Board Member',
          startMonth: '9',
          startYear: '2022',
          endMonth: '6',
          endYear: '2024',
          bulletPoints: [
            'Provided strategic guidance on €25M scholarship fund supporting STEM and business students',
            'Led fundraising initiatives securing €800K from German DAX companies and family offices',
            'Mentored 15+ students transitioning from German universities to investment banking careers',
          ],
          isCurrent: false
        }],
        skillCategories: [{
          name: 'Financial Modeling & Analysis',
          content: 'DCF, LBO, M&A Comps, Credit Analysis, Portfolio Optimization'
        }, {
          name: 'Technical Skills',
          content: 'Advanced Excel, PowerPoint, Bloomberg Terminal, Thomson Reuters Eikon, VBA'
        }, {
          name: 'Languages',
          content: 'German (Native), English (Fluent), French (Conversational)'
        }]
      }
      
      setCvData(sampleData)
      generatePreview(getCvData())
    }

    const scrollToNewEntry = async (payload) => {
      await nextTick()
      
      try {
        let targetElement = null
        if (payload.type === 'education') {
          const educationSection = Array.from(document.querySelectorAll('.form-section h2')).find(h2 => 
            h2.textContent.includes('Education')
          )?.closest('.form-section')
          if (educationSection) {
            targetElement = educationSection.querySelectorAll('.form-card')[payload.index]
          }
        } else if (payload.type === 'experience') {
          const experienceSection = Array.from(document.querySelectorAll('.form-section h2')).find(h2 => 
            h2.textContent.includes('Professional Experience')
          )?.closest('.form-section')
          if (experienceSection) {
            targetElement = experienceSection.querySelectorAll('.form-card')[payload.index]
          }
        } else if (payload.type === 'activity') {
          const activitySection = Array.from(document.querySelectorAll('.form-section h2')).find(h2 => 
            h2.textContent.includes('Extracurricular Activities')
          )?.closest('.form-section')
          if (activitySection) {
            targetElement = activitySection.querySelectorAll('.form-card')[payload.index]
          }
        }
        
        if (targetElement) {
          targetElement.scrollIntoView({ 
            behavior: 'smooth', 
            block: 'center' 
          })
          
          // Brief highlight effect using config
          targetElement.style.transition = 'box-shadow 0.3s ease'
          targetElement.style.boxShadow = '0 0 0 3px rgba(251, 146, 60, 0.4)'
          setTimeout(() => {
            if (targetElement.style) {
              targetElement.style.boxShadow = ''
            }
          }, CV_CONFIG.ui.highlightDuration)
        }
      } catch (error) {
        console.error('Error scrolling to new entry:', error)
      }
    }

    // Handle preview mode toggle
    const handlePreviewModeToggle = () => {
      console.log('🔄 Preview mode toggled to:', isPdfPreviewMode.value ? 'PDF Preview' : 'Live Preview')
    }

    // Handle page count changes from PDF preview
    const handlePageCountChange = (pageCount) => {
      console.log('📄 PDF Preview page count changed:', pageCount)
    }

    // References checking and download handlers
    const getCurrentCvId = () => {
      const config = getConfigFromWindow()
      return config.cvId
    }

    const updateReferencesInfo = async () => {
      const cvId = getCurrentCvId()
      if (cvId && isAuthenticated.value) {
        try {
          const result = await ApiService.checkReferences(cvId)
          hasReferences.value = result.has_references
          referencesInfo.value = result.references_info || null
        } catch (error) {
          console.warn('Failed to check references:', error)
        }
      } else {
        hasReferences.value = false
        referencesInfo.value = null
      }
    }

    const handleCvOnlyDownload = async () => {
      await handleActualDownload()
    }

    const handleCvWithReferencesDownload = async () => {
      const cvId = getCurrentCvId()
      if (!cvId) {
        console.error('Cannot download CV with references: No CV ID available')
        return
      }

      try {
        const cvData = getCvData()
        const element = await getPreviewElement()
        
        const result = await generateCvWithReferences(cvData, { $el: element }, cvId)
        
        if (result.success) {
          successMessage.value = 'CV with references downloaded successfully!'
          emit('cv-downloaded', { success: true, filename: result.filename, withReferences: true })
        } else {
          emit('cv-downloaded', { success: false, error: result.error, withReferences: true })
        }
      } catch (error) {
        console.error('Error downloading CV with references:', error)
        emit('cv-downloaded', { success: false, error: error.message, withReferences: true })
      } finally {
        clearMessages()
      }
    }

    // Watch for changes in authentication status to update references info
    watch(isAuthenticated, async (newValue) => {
      if (newValue) {
        await updateReferencesInfo()
      } else {
        hasReferences.value = false
        referencesInfo.value = null
      }
    })

    // Watch for changes in CV ID to update references info
    watch(() => getCurrentCvId(), async (newCvId) => {
      if (newCvId && isAuthenticated.value) {
        await updateReferencesInfo()
      }
    })

    // Add handler for reference document changes
    const refreshReferencesInfo = async (data) => {
      console.log('📎 Reference document changes detected, refreshing reference info...', data)
      
      if (data && data.documentCount > 0) {
        hasReferences.value = true
        
        if (!referencesInfo.value) {
          referencesInfo.value = {
            total_references: data.documentCount,
            has_references: true,
            references_by_section: {}
          }
        } else {
          referencesInfo.value.total_references = Math.max(
            referencesInfo.value.total_references || 0,
            data.documentCount
          )
          referencesInfo.value.has_references = true
        }
      }
      
      try {
        await updateReferencesInfo()
      } catch (error) {
        console.error('❌ Error refreshing reference info:', error)
      }
    }

    // Cleanup
    onMounted(() => {
      return () => {
        stopAutoSave()
        clearTimeout(debounceTimer)
      }
    })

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
      skillCategories,
      isFormEmpty,
      getCvData,
      
      // Preview
      isPreviewLoading,
      previewError,
      previewHtml,
      previewContainer,
      useClientSidePreview,
      debouncedUpdatePreview,
      refreshPreview,
      isPdfPreviewMode,
      handlePreviewModeToggle,
      handlePageCountChange,
      
      // Loading
      isSaving,
      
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
      hideSaveDraftModal,
      loadSampleData,
      scrollToNewEntry,
      
      // References
      hasReferences,
      referencesInfo,
      getCurrentCvId,
      handleCvOnlyDownload,
      handleCvWithReferencesDownload,
      refreshReferencesInfo
    }
  }
}
</script>

<style scoped>
/* Styles are imported from cvCreator.css */
</style>
