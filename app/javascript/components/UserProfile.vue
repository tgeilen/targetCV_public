<template>
  <div class="page-container" :class="{ 'dark': isDarkMode }">
    <!-- Header -->
    <header class="app-header sticky top-0 z-50 shadow-sm bg-white dark:bg-gray-800">
      <div class="section-container-header">
        <div class="flex justify-between items-center h-16">
          <div class="flex items-center">
            <router-link to="/" class="logo-link flex items-center">
              <img :src="logoImage" alt="cv-tool.com Logo" class="h-8 w-auto hidden sm:block" />
            </router-link>
          </div>
          <div class="flex items-center space-x-4">
            <!-- Profile specific buttons -->
            <button @click="showClearModal" class="btn-clear">
              <!-- Mobile: Show only icon -->
              <svg class="w-5 h-5 sm:hidden" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path>
              </svg>
              <!-- Desktop: Show text -->
              <span class="hidden sm:inline">Clear All</span>
            </button>
              <button @click="saveProfile" class="btn-save-profile" :disabled="isSaving">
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
                <span class="hidden sm:inline ">Save Profile</span>
              </span>
            </button>
            <UserDropdown 
              :current-user="{ full_name: personalInfo.fullName, email: personalInfo.email }"
              @logout="handleLogout"
            />
          </div>
        </div>
      </div>
    </header>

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
            Are you sure you want to clear all profile information? This will remove all personal information, education, experience, and activities data.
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

    <!-- Unsaved Changes Confirmation Modal -->
    <UnsavedChangesModal
      :is-open="showUnsavedChangesModal"
      :is-saving="isSaving"
      @close="hideUnsavedChangesModal"
      @discard="discardChangesAndLeave"
      @save-and-leave="saveAndLeave"
    />

    <!-- Missing Data Warning Modal -->
    <div v-if="showMissingDataModal" class="modal-overlay" @click="closeMissingDataModal">
      <div class="modal-content" @click.stop>
        <div class="modal-header">
          <h3 class="modal-title">Missing Information Detected</h3>
          <button @click="closeMissingDataModal" class="modal-close">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
            </svg>
          </button>
        </div>
        <div class="modal-body">
          <div class="modal-icon">
            <svg class="w-16 h-16 text-orange-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z"></path>
            </svg>
          </div>
          <p class="modal-message">
            We found {{ missingFieldsCount }} field(s) with missing or unclear data. 
            Please review and complete these fields before saving your profile.
          </p>
          <div class="missing-fields-list">
            <h4 class="text-sm font-semibold text-gray-700 dark:text-gray-300 mb-2">Fields needing attention:</h4>
            <ul class="text-sm text-gray-600 dark:text-gray-400 space-y-1">
              <li v-for="field in missingFieldsList" :key="field" class="flex items-center">
                <svg class="w-4 h-4 mr-2 text-red-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                </svg>
                {{ field }}
              </li>
            </ul>
          </div>
        </div>
        <div class="modal-footer">
          <button @click="closeMissingDataModal" class="btn-cancel">
            Review Fields
          </button>
          <button @click="saveProfileAnyway" class="btn-warning">
            Save Anyway
          </button>
        </div>
      </div>
    </div>

    <!-- CV Upload Modal -->
    <div v-if="showUploadModal" class="modal-overlay" @click="closeUploadModal">
      <div class="modal-content upload-modal" @click.stop>
        <div class="modal-header">
          <h3 class="modal-title">Upload Your CV</h3>
          <button @click="closeUploadModal" class="modal-close">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
            </svg>
          </button>
        </div>
        <div class="modal-body">
          <!-- File Upload Area -->
          <div 
            @dragover="handleDragOver"
            @drop="handleDrop"
            class="upload-area"
          >
            <div v-if="!uploadedFile" class="upload-placeholder">
              <svg class="w-16 h-16 mx-auto text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 16a4 4 0 01-.88-7.903A5 5 0 1115.9 6L16 6a5 5 0 011 9.9M15 13l-3-3m0 0l-3 3m3-3v12"></path>
              </svg>
              <div>
                <p class="text-lg font-medium text-gray-900 dark:text-white">Drop your CV here or click to browse</p>
                <p class="text-sm text-gray-500 dark:text-gray-400 mt-2">Supports PDF, DOC, DOCX, JPG, PNG, GIF, TXT (Max 10MB)</p>
              </div>
              <input 
                type="file" 
                @change="handleFileUpload"
                accept=".pdf,.doc,.docx,.jpg,.jpeg,.png,.gif,.txt"
                class="hidden"
                id="cv-upload-profile"
              />
              <label for="cv-upload-profile" class="btn-upload-file">
                Choose File
              </label>
            </div>

            <div v-else class="upload-success">
              <svg class="w-16 h-16 mx-auto text-green-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path>
              </svg>
              <div>
                <p class="text-lg font-medium text-gray-900 dark:text-white">{{ uploadedFile.name }}</p>
                <p class="text-sm text-gray-500 dark:text-gray-400">{{ (uploadedFile.size / 1024 / 1024).toFixed(2) }} MB</p>
              </div>
              <button 
                @click="uploadedFile = null"
                class="text-sm text-gray-500 hover:text-gray-700 dark:text-gray-400 dark:hover:text-gray-200"
              >
                Choose different file
              </button>
            </div>
          </div>

          <!-- Upload Progress -->
          <div v-if="isUploading" class="upload-progress">
            <div class="loading-spinner"></div>
            <p class="text-gray-600 dark:text-gray-400">{{ uploadProgress }}</p>
            <p class="text-sm text-gray-500 dark:text-gray-500 mt-2">This may take 10-15 seconds</p>
          </div>
        </div>
        <div class="modal-footer">
          <button @click="closeUploadModal" class="btn-cancel">
            Cancel
          </button>
          <button 
            @click="uploadAndPopulateProfile" 
            :disabled="!uploadedFile || isUploading"
            class="btn-upload"
          >
            <span v-if="isUploading" class="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin mr-2"></span>
            {{ isUploading ? 'Processing...' : 'Upload & Populate' }}
          </button>
        </div>
      </div>
    </div>

    <!-- Success/Error Messages -->
    <div v-if="successMessage" class="alert alert-success">
      <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
      </svg>
      {{ successMessage }}
    </div>
    
    <div v-if="errorMessage" class="alert alert-error">
      <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
      </svg>
      {{ errorMessage }}
    </div>

    <!-- Main Content -->
    <main class="cv-creator-main">
      <div class="profile-container">
        <div class="section-container-form">
          <div class="profile-header">
            <h1 class="profile-title">My Profile</h1>
            <p class="profile-subtitle">Manage your personal information, education, experience, activities, and skills & interests</p>
          </div>

          <!-- Upload Banner (only show for empty profiles) -->
          <div v-if="isProfileEmpty && showUploadBanner" class="upload-banner">
            <div class="upload-banner-content">
              <div class="upload-banner-icon">
                <svg class="w-8 h-8 text-orange-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 16a4 4 0 01-.88-7.903A5 5 0 1115.9 6L16 6a5 5 0 011 9.9M15 13l-3-3m0 0l-3 3m3-3v12"></path>
                </svg>
              </div>
              <div class="upload-banner-text">
                <h3 class="upload-banner-title">Quick Start: Upload Your Existing CV</h3>
                <p class="upload-banner-description">Save time by uploading your current CV. We'll extract your information automatically.</p>
              </div>
              <div class="upload-banner-actions">
                <button @click="showUploadModal = true" class="btn-upload-cv">
                  Upload CV
                </button>
                <button @click="showUploadBanner = false" class="btn-skip">
                  Skip and enter manually
                </button>
              </div>
            </div>
          </div>

          <div class="max-w-4xl mx-auto pb-0 mb-2">
            <form @submit.prevent="saveProfile" class="cv-form">
              <!-- Personal Information Component -->
              <PersonalInfoForm 
                :personal-info="personalInfo"
                :highlighted-fields="highlightedFields.personalInfo"
                @update:personal-info="personalInfo = $event"
                @field-changed="handleFieldChange"
              />

              <!-- Education Component -->
              <EducationForm 
                :education-list="educationList"
                :highlighted-fields="highlightedFields.education"
                @update:education-list="educationList = $event"
                @field-changed="handleFieldChange"
                @scroll-to-new="scrollToNewEntry"
              />

              <!-- Experience Component -->
              <ExperienceForm 
                :experience-list="experienceList"
                :highlighted-fields="highlightedFields.experience"
                @update:experience-list="experienceList = $event"
                @field-changed="handleFieldChange"
                @scroll-to-new="scrollToNewEntry"
              />

              <!-- Activities Component -->
              <ActivitiesForm 
                :activities-list="activitiesList"
                :highlighted-fields="highlightedFields.activities"
                @update:activities-list="activitiesList = $event"
                @field-changed="handleFieldChange"
                @scroll-to-new="scrollToNewEntry"
              />

              <!-- Skills & Interests Component -->
              <SkillCategoriesForm 
                :skill-categories="skillCategories"
                :highlighted-fields="highlightedFields.skillCategories"
                @update:skill-categories="skillCategories = $event"
                @field-changed="handleFieldChange"
                @scroll-to-new="scrollToNewEntry"
              />
            </form>
          </div>
        </div>
      </div>
    </main>
  </div>
</template>

<script>
import { ref, computed, onMounted, onUnmounted, nextTick } from 'vue'
import { useRouter } from 'vue-router'
import logoImage from '../assets/icons/cv-tool.png'
import PersonalInfoForm from './PersonalInfoForm.vue'
import EducationForm from './EducationForm.vue'
import ExperienceForm from './ExperienceForm.vue'
import ActivitiesForm from './ActivitiesForm.vue'
import UnsavedChangesModal from './UnsavedChangesModal.vue'
import UserDropdown from './UserDropdown.vue'
import SkillCategoriesForm from './SkillCategoriesForm.vue'

export default {
  name: 'UserProfile',
  components: {
    PersonalInfoForm,
    EducationForm,
    ExperienceForm,
    ActivitiesForm,
    UnsavedChangesModal,
    UserDropdown,
    SkillCategoriesForm
  },
  setup() {
    const router = useRouter()
    const isDarkMode = ref(false)
    const isSaving = ref(false)
    const showClearConfirmModal = ref(false)
    const showUnsavedChangesModal = ref(false)
    const pendingNavigation = ref(null)
    const successMessage = ref('')
    const errorMessage = ref('')
    const hasUnsavedChanges = ref(false)
    let mediaQuery = null

    // Data refs matching CV creator structure
    const personalInfo = ref({
      fullName: '',
      email: '',
      phone: '',
      location: ''
    })

    const educationList = ref([{
      institution: '',
      location: '',
      startMonth: '',
      startYear: '',
      endMonth: '',
      endYear: '',
      programName: '',
      programType: '',
      gpa: '',
      bulletPoints: [''],
      isCurrent: false
    }])

    const experienceList = ref([{
      jobTitle: '',
      company: '',
      startMonth: '',
      startYear: '',
      endMonth: '',
      endYear: '',
      location: '',
      companyDescription: '',
      bulletPoints: [''],
      isCurrent: false
    }])

    const activitiesList = ref([{
      organization: '',
      role: '',
      startMonth: '',
      startYear: '',
      endMonth: '',
      endYear: '',
      bulletPoints: [''],
      isCurrent: false
    }])

    const skillCategories = ref([{
      name: '',
      content: ''
    }])

    // Upload-related state
    const showUploadModal = ref(false)
    const uploadedFile = ref(null)
    const isUploading = ref(false)
    const uploadProgress = ref('')
    const highlightedFields = ref({
      personalInfo: [],
      education: [],
      experience: [],
      activities: [],
      skillCategories: []
    })
    const showUploadBanner = ref(true)

    // Missing data modal state
    const showMissingDataModal = ref(false)
    const missingFieldsCount = ref(0)
    const missingFieldsList = ref([])

    // Track original data to detect changes
    const originalData = ref({
      personalInfo: {},
      educationList: [],
      experienceList: [],
      activitiesList: [],
      skillCategories: []
    })

    // Check if profile is empty (all default/empty values)
    const isProfileEmpty = computed(() => {
      // Check personal info
      const personalInfoEmpty = !personalInfo.value.fullName && 
                               !personalInfo.value.email && 
                               !personalInfo.value.phone && 
                               !personalInfo.value.location
      
      // Check education (only one entry with empty fields)
      const educationEmpty = educationList.value.length === 1 && 
                            !educationList.value[0].institution && 
                            !educationList.value[0].programName
      
      // Check experience (only one entry with empty fields)
      const experienceEmpty = experienceList.value.length === 1 && 
                             !experienceList.value[0].jobTitle && 
                             !experienceList.value[0].company
      
      // Check activities (only one entry with empty fields)
      const activitiesEmpty = activitiesList.value.length === 1 && 
                             !activitiesList.value[0].organization && 
                             !activitiesList.value[0].role
      
      // Check skill categories (only one entry with empty fields)
      const skillsEmpty = skillCategories.value.length === 1 && 
                         !skillCategories.value[0].name && 
                         !skillCategories.value[0].content
      
      // Profile is empty if:
      // 1. All sections are empty, OR
      // 2. Only personal info has data but other sections are empty (after "Clear All")
      const onlyPersonalInfo = !personalInfoEmpty && educationEmpty && experienceEmpty && activitiesEmpty && skillsEmpty
      const completelyEmpty = personalInfoEmpty && educationEmpty && experienceEmpty && activitiesEmpty && skillsEmpty
      
      return completelyEmpty || onlyPersonalInfo
    })

    // Check if data has changed from original
    const checkForChanges = () => {
      const currentData = {
        personalInfo: personalInfo.value,
        educationList: educationList.value,
        experienceList: experienceList.value,
        activitiesList: activitiesList.value,
        skillCategories: skillCategories.value
      }
      
      hasUnsavedChanges.value = JSON.stringify(currentData) !== JSON.stringify(originalData.value)
    }

    // Store original data after loading or saving
    const storeOriginalData = () => {
      originalData.value = {
        personalInfo: JSON.parse(JSON.stringify(personalInfo.value)),
        educationList: JSON.parse(JSON.stringify(educationList.value)),
        experienceList: JSON.parse(JSON.stringify(experienceList.value)),
        activitiesList: JSON.parse(JSON.stringify(activitiesList.value)),
        skillCategories: JSON.parse(JSON.stringify(skillCategories.value))
      }
      hasUnsavedChanges.value = false
    }

    // Router navigation guard
    const handleRouteLeave = (to) => {
      if (hasUnsavedChanges.value) {
        pendingNavigation.value = to
        showUnsavedChangesModal.value = true
        return false // Prevent navigation
      }
      return true // Allow navigation
    }

    // Browser beforeunload event
    const handleBeforeUnload = (event) => {
      if (hasUnsavedChanges.value) {
        event.preventDefault()
        event.returnValue = '' // Required for some browsers
        return ''
      }
    }

    // CSRF token helper
    const getCSRFToken = () => {
      const meta = document.querySelector('meta[name="csrf-token"]')
      return meta ? meta.getAttribute('content') : null
    }

    // Convert camelCase to snake_case for Rails
    const toSnakeCase = (obj) => {
      if (Array.isArray(obj)) {
        return obj.map(toSnakeCase)
      } else if (obj !== null && typeof obj === 'object') {
        const result = {}
        for (const [key, value] of Object.entries(obj)) {
          const snakeKey = key.replace(/([A-Z])/g, '_$1').toLowerCase()
          result[snakeKey] = toSnakeCase(value)
        }
        return result
      }
      return obj
    }

    // Show messages with auto-hide
    const showMessage = (message, type = 'success') => {
      if (type === 'success') {
        successMessage.value = message
        errorMessage.value = ''
      } else {
        errorMessage.value = message
        successMessage.value = ''
      }
      
      setTimeout(() => {
        successMessage.value = ''
        errorMessage.value = ''
      }, 5000)
    }

    const handleFieldChange = () => {
      // Clear any existing messages when user starts editing
      successMessage.value = ''
      errorMessage.value = ''
      
      // Check for changes
      checkForChanges()
    }

    const fetchUserData = async () => {
      try {
        const response = await fetch('/api/users/current', {
          headers: {
            'Accept': 'application/json'
          }
        })
        
        if (!response.ok) {
          throw new Error('Failed to fetch user data')
        }

        const data = await response.json()
        if (data.success && data.user) {
          // Load personal info
          if (data.user.personal_info) {
            personalInfo.value = {
              fullName: data.user.personal_info.full_name || '',
              email: data.user.personal_info.email || '',
              phone: data.user.personal_info.phone || '',
              location: data.user.personal_info.location || ''
            }
          }

          // Load education list
          if (data.user.education_list && data.user.education_list.length > 0) {
            educationList.value = data.user.education_list.map(edu => ({
              institution: edu.institution || '',
              location: edu.location || '',
              startMonth: edu.start_month || '',
              startYear: edu.start_year || '',
              endMonth: edu.end_month || '',
              endYear: edu.end_year || '',
              programName: edu.program_name || '',
              programType: edu.program_type || '',
              gpa: edu.gpa || '',
              bulletPoints: edu.bullet_points || [''],
              isCurrent: edu.is_current || false
            }))
          }

          // Load experience list
          if (data.user.experience_list && data.user.experience_list.length > 0) {
            experienceList.value = data.user.experience_list.map(exp => ({
              jobTitle: exp.job_title || '',
              company: exp.company || '',
              startMonth: exp.start_month || '',
              startYear: exp.start_year || '',
              endMonth: exp.end_month || '',
              endYear: exp.end_year || '',
              location: exp.location || '',
              companyDescription: exp.company_description || '',
              bulletPoints: exp.bullet_points || [''],
              isCurrent: exp.is_current || false
            }))
          }

          // Load activities list
          if (data.user.activities_list && data.user.activities_list.length > 0) {
            activitiesList.value = data.user.activities_list.map(act => ({
              organization: act.organization || '',
              role: act.role || '',
              startMonth: act.start_month || '',
              startYear: act.start_year || '',
              endMonth: act.end_month || '',
              endYear: act.end_year || '',
              bulletPoints: act.bullet_points || [''],
              isCurrent: act.is_current || false
            }))
          }

          // Load skill categories
          if (data.user.skill_categories && data.user.skill_categories.length > 0) {
            skillCategories.value = data.user.skill_categories.map(cat => ({
              name: cat.name || '',
              content: cat.content || ''
            }))
          }

          // Store as original data after loading
          storeOriginalData()
        }
      } catch (error) {
        console.error('Error fetching user data:', error)
        showMessage('Failed to load profile data', 'error')
      }
    }

    const checkForMissingData = () => {
      const missingFields = []
      
      // Check personal info
      if (!personalInfo.value.fullName || personalInfo.value.fullName === 'null') {
        missingFields.push('Full Name')
      }
      if (!personalInfo.value.email || personalInfo.value.email === 'null') {
        missingFields.push('Email')
      }
      if (!personalInfo.value.phone || personalInfo.value.phone === 'null') {
        missingFields.push('Phone')
      }
      if (!personalInfo.value.location || personalInfo.value.location === 'null') {
        missingFields.push('Location')
      }

      // Check education
      educationList.value.forEach((edu, index) => {
        if (!edu.institution || edu.institution === 'null') {
          missingFields.push(`Education ${index + 1} - Institution`)
        }
        if (!edu.programName || edu.programName === 'null') {
          missingFields.push(`Education ${index + 1} - Program Name`)
        }
      })

      // Check experience
      experienceList.value.forEach((exp, index) => {
        if (!exp.jobTitle || exp.jobTitle === 'null') {
          missingFields.push(`Experience ${index + 1} - Job Title`)
        }
        if (!exp.company || exp.company === 'null') {
          missingFields.push(`Experience ${index + 1} - Company`)
        }
      })

      // Check activities
      activitiesList.value.forEach((act, index) => {
        if (!act.organization || act.organization === 'null') {
          missingFields.push(`Activity ${index + 1} - Organization`)
        }
        if (!act.role || act.role === 'null') {
          missingFields.push(`Activity ${index + 1} - Role`)
        }
      })

      // Check skill categories
      skillCategories.value.forEach((skill, index) => {
        if (!skill.name || skill.name === 'null') {
          missingFields.push(`Skill Category ${index + 1} - Name`)
        }
        if (!skill.content || skill.content === 'null') {
          missingFields.push(`Skill Category ${index + 1} - Content`)
        }
      })

      return missingFields
    }

    const saveProfile = async () => {
      try {
        isSaving.value = true

        // Check for missing data before saving
        const missingFields = checkForMissingData()
        if (missingFields.length > 0) {
          missingFieldsCount.value = missingFields.length
          missingFieldsList.value = missingFields
          showMissingDataModal.value = true
          isSaving.value = false
          return
        }

        const profileData = {
          personalInfo: personalInfo.value,
          educationList: educationList.value,
          experienceList: experienceList.value,
          activitiesList: activitiesList.value,
          skillCategories: skillCategories.value
        }

        const response = await fetch('/api/users/update_profile', {
          method: 'PATCH',
          headers: {
            'Content-Type': 'application/json',
            'X-CSRF-Token': getCSRFToken(),
            'Accept': 'application/json'
          },
          body: JSON.stringify({ profile_data: toSnakeCase(profileData) })
        })

        const data = await response.json()
        if (data.success) {
          showMessage('Profile saved successfully!')
          // Store as original data after successful save
          storeOriginalData()
        } else {
          showMessage(data.message || 'Failed to save profile', 'error')
        }
      } catch (error) {
        console.error('Error saving profile:', error)
        showMessage('Error saving profile. Please try again.', 'error')
      } finally {
        isSaving.value = false
      }
    }

    const closeMissingDataModal = () => {
      showMissingDataModal.value = false
      missingFieldsCount.value = 0
      missingFieldsList.value = []
    }

    const saveProfileAnyway = async () => {
      closeMissingDataModal()
      // Call saveProfile again, but this time skip the missing data check
      await saveProfileWithoutValidation()
    }

    const saveProfileWithoutValidation = async () => {
      try {
        isSaving.value = true

        const profileData = {
          personalInfo: personalInfo.value,
          educationList: educationList.value,
          experienceList: experienceList.value,
          activitiesList: activitiesList.value,
          skillCategories: skillCategories.value
        }

        const response = await fetch('/api/users/update_profile', {
          method: 'PATCH',
          headers: {
            'Content-Type': 'application/json',
            'X-CSRF-Token': getCSRFToken(),
            'Accept': 'application/json'
          },
          body: JSON.stringify({ profile_data: toSnakeCase(profileData) })
        })

        const data = await response.json()
        if (data.success) {
          showMessage('Profile saved successfully!')
          // Store as original data after successful save
          storeOriginalData()
        } else {
          showMessage(data.message || 'Failed to save profile', 'error')
        }
      } catch (error) {
        console.error('Error saving profile:', error)
        showMessage('Error saving profile. Please try again.', 'error')
      } finally {
        isSaving.value = false
      }
    }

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
        } else if (payload.type === 'skill') {
          const skillsSection = Array.from(document.querySelectorAll('.form-section h2')).find(h2 => 
            h2.textContent.includes('Skills & Interests')
          )?.closest('.form-section')
          if (skillsSection) {
            targetElement = skillsSection.querySelectorAll('.form-card')[payload.index]
          }
        }
        
        if (targetElement) {
          targetElement.scrollIntoView({ 
            behavior: 'smooth', 
            block: 'center' 
          })
          
          // Add highlight effect
          targetElement.style.transition = 'box-shadow 0.3s ease'
          targetElement.style.boxShadow = '0 0 0 3px rgba(251, 146, 60, 0.4)'
          setTimeout(() => {
            if (targetElement.style) {
              targetElement.style.boxShadow = ''
            }
          }, 2000)
        }
      } catch (error) {
        console.error('Error scrolling to new entry:', error)
      }
    }

    const showClearModal = () => {
      showClearConfirmModal.value = true
    }

    const hideClearModal = () => {
      showClearConfirmModal.value = false
    }

    const confirmClearAll = () => {
      // Reset all form data
      personalInfo.value = {
        fullName: '',
        email: '',
        phone: '',
        location: ''
      }
      educationList.value = [{
        institution: '',
        location: '',
        startMonth: '',
        startYear: '',
        endMonth: '',
        endYear: '',
        programName: '',
        programType: '',
        gpa: '',
        bulletPoints: [''],
        isCurrent: false
      }]
      experienceList.value = [{
        jobTitle: '',
        company: '',
        startMonth: '',
        startYear: '',
        endMonth: '',
        endYear: '',
        location: '',
        companyDescription: '',
        bulletPoints: [''],
        isCurrent: false
      }]
      activitiesList.value = [{
        organization: '',
        role: '',
        startMonth: '',
        startYear: '',
        endMonth: '',
        endYear: '',
        bulletPoints: [''],
        isCurrent: false
      }]
      skillCategories.value = [{
        name: '',
        content: ''
      }]
      
      hideClearModal()
      showMessage('All profile data cleared')
      
      // Update original data to reflect the cleared state
      storeOriginalData()
    }

    // Unsaved changes modal handlers
    const hideUnsavedChangesModal = () => {
      showUnsavedChangesModal.value = false
      pendingNavigation.value = null
    }

    const discardChangesAndLeave = () => {
      hasUnsavedChanges.value = false // Temporarily disable change detection
      hideUnsavedChangesModal()
      
      if (pendingNavigation.value) {
        router.push(pendingNavigation.value)
      }
    }

    const saveAndLeave = async () => {
      await saveProfile()
      
      if (!hasUnsavedChanges.value) { // Save was successful
        hideUnsavedChangesModal()
        
        if (pendingNavigation.value) {
          router.push(pendingNavigation.value)
        }
      }
    }

    // Upload modal methods
    const closeUploadModal = () => {
      showUploadModal.value = false
      uploadedFile.value = null
      isUploading.value = false
      uploadProgress.value = ''
    }

    const handleFileUpload = (event) => {
      const file = event.target.files[0]
      if (file) {
        uploadedFile.value = file
      }
    }

    const handleDragOver = (event) => {
      event.preventDefault()
    }

    const handleDrop = (event) => {
      event.preventDefault()
      const files = event.dataTransfer.files
      if (files.length > 0) {
        uploadedFile.value = files[0]
      }
    }

    const uploadAndPopulateProfile = async () => {
      if (!uploadedFile.value) return

      try {
        isUploading.value = true
        uploadProgress.value = 'Uploading file...'

        const formData = new FormData()
        formData.append('file', uploadedFile.value)

        const response = await fetch('/api/cv_parser/upload', {
          method: 'POST',
          headers: {
            'Accept': 'application/json',
            'X-CSRF-Token': getCSRFToken()
          },
          body: formData
        })

        uploadProgress.value = 'Processing CV...'

        const data = await response.json()
        
        if (data.success && data.cv_data) {
          uploadProgress.value = 'Populating profile...'
          
          // Populate profile with extracted data
          await populateFromParsedCV(data.cv_data)
          
          // Close modal and show success
          closeUploadModal()
          showUploadBanner.value = false
          showMessage('CV uploaded successfully! Please review highlighted fields before saving.', 'success')
        } else {
          throw new Error(data.message || 'Failed to parse CV')
        }
      } catch (error) {
        console.error('Error uploading CV:', error)
        showMessage('Failed to upload CV. Please try again.', 'error')
      } finally {
        isUploading.value = false
        uploadProgress.value = ''
      }
    }

    const populateFromParsedCV = (cvData) => {
      // Reset highlighted fields
      highlightedFields.value = {
        personalInfo: [],
        education: [],
        experience: [],
        activities: [],
        skillCategories: []
      }

      // Populate personal info
      if (cvData.personal_info) {
        const personalInfoData = cvData.personal_info
        personalInfo.value = {
          fullName: personalInfoData.full_name || '',
          email: personalInfoData.email || '',
          phone: personalInfoData.phone || '',
          location: personalInfoData.location || ''
        }

        // Track fields that need review
        if (!personalInfoData.full_name || personalInfoData.full_name === 'null') highlightedFields.value.personalInfo.push('fullName')
        if (!personalInfoData.email || personalInfoData.email === 'null') highlightedFields.value.personalInfo.push('email')
        if (!personalInfoData.phone || personalInfoData.phone === 'null') highlightedFields.value.personalInfo.push('phone')
        if (!personalInfoData.location || personalInfoData.location === 'null') highlightedFields.value.personalInfo.push('location')
      }

      // Populate education
      if (cvData.education_list && cvData.education_list.length > 0) {
        educationList.value = cvData.education_list.map((edu, index) => {
          const educationEntry = {
            institution: edu.institution || '',
            location: edu.location || '',
            startMonth: edu.start_month || '',
            startYear: edu.start_year || '',
            endMonth: edu.end_month || '',
            endYear: edu.end_year || '',
            programName: edu.program_name || '',
            programType: edu.program_type || '',
            gpa: edu.gpa || '',
            bulletPoints: edu.bullet_points || [''],
            isCurrent: edu.is_current || false
          }

          // Track fields that need review
          const fieldsNeedingReview = []
          if (!edu.institution || edu.institution === 'null') fieldsNeedingReview.push('institution')
          if (!edu.location || edu.location === 'null') fieldsNeedingReview.push('location')
          if (!edu.program_name || edu.program_name === 'null') fieldsNeedingReview.push('programName')
          if (!edu.gpa || edu.gpa === 'null') fieldsNeedingReview.push('gpa')
          
          if (fieldsNeedingReview.length > 0) {
            highlightedFields.value.education.push({ index, fields: fieldsNeedingReview })
          }

          return educationEntry
        })
      }

      // Populate experience
      if (cvData.experience_list && cvData.experience_list.length > 0) {
        experienceList.value = cvData.experience_list.map((exp, index) => {
          const experienceEntry = {
            jobTitle: exp.job_title || '',
            company: exp.company || '',
            startMonth: exp.start_month || '',
            startYear: exp.start_year || '',
            endMonth: exp.end_month || '',
            endYear: exp.end_year || '',
            location: exp.location || '',
            companyDescription: exp.company_description || '',
            bulletPoints: exp.bullet_points || [''],
            isCurrent: exp.is_current || false
          }

          // Track fields that need review
          const fieldsNeedingReview = []
          if (!exp.job_title || exp.job_title === 'null') fieldsNeedingReview.push('jobTitle')
          if (!exp.company || exp.company === 'null') fieldsNeedingReview.push('company')
          if (!exp.location || exp.location === 'null') fieldsNeedingReview.push('location')
          if (!exp.company_description || exp.company_description === 'null') fieldsNeedingReview.push('companyDescription')
          
          if (fieldsNeedingReview.length > 0) {
            highlightedFields.value.experience.push({ index, fields: fieldsNeedingReview })
          }

          return experienceEntry
        })
      }

      // Populate activities
      if (cvData.activities_list && cvData.activities_list.length > 0) {
        activitiesList.value = cvData.activities_list.map((act, index) => {
          const activityEntry = {
            organization: act.organization || '',
            role: act.role || '',
            startMonth: act.start_month || '',
            startYear: act.start_year || '',
            endMonth: act.end_month || '',
            endYear: act.end_year || '',
            bulletPoints: act.bullet_points || [''],
            isCurrent: act.is_current || false
          }

          // Track fields that need review
          const fieldsNeedingReview = []
          if (!act.organization || act.organization === 'null') fieldsNeedingReview.push('organization')
          if (!act.role || act.role === 'null') fieldsNeedingReview.push('role')
          
          if (fieldsNeedingReview.length > 0) {
            highlightedFields.value.activities.push({ index, fields: fieldsNeedingReview })
          }

          return activityEntry
        })
      }

      // Populate skill categories
      if (cvData.skill_categories_list && cvData.skill_categories_list.length > 0) {
        skillCategories.value = cvData.skill_categories_list.map((skill, index) => {
          const skillEntry = {
            name: skill.category_name || '',
            content: skill.content || ''
          }

          // Track fields that need review
          const fieldsNeedingReview = []
          if (!skill.category_name || skill.category_name === 'null') fieldsNeedingReview.push('name')
          if (!skill.content || skill.content === 'null') fieldsNeedingReview.push('content')
          
          if (fieldsNeedingReview.length > 0) {
            highlightedFields.value.skillCategories.push({ index, fields: fieldsNeedingReview })
          }

          return skillEntry
        })
      }

      // Trigger change detection
      checkForChanges()
    }

    onMounted(async () => {
      // Set up dark mode
      mediaQuery = window.matchMedia('(prefers-color-scheme: dark)')
      isDarkMode.value = mediaQuery.matches
      
      mediaQuery.addEventListener('change', (e) => {
        isDarkMode.value = e.matches
      })

      // Fetch user data
      await fetchUserData()

      // Set up navigation guard
      router.beforeEach((to, from) => {
        if (from.path === '/profile') {
          return handleRouteLeave(to)
        }
        return true
      })

      // Set up browser beforeunload event
      window.addEventListener('beforeunload', handleBeforeUnload)
    })

    onUnmounted(() => {
      // Clean up event listeners
      if (window) {
        window.removeEventListener('beforeunload', handleBeforeUnload)
      }
    })

    return {
      isDarkMode,
      isSaving,
      showClearConfirmModal,
      showUnsavedChangesModal,
      successMessage,
      errorMessage,
      hasUnsavedChanges,
      personalInfo,
      educationList,
      experienceList,
      activitiesList,
      skillCategories,
      handleFieldChange,
      saveProfile,
      handleLogout,
      scrollToNewEntry,
      showClearModal,
      hideClearModal,
      confirmClearAll,
      hideUnsavedChangesModal,
      discardChangesAndLeave,
      saveAndLeave,
      logoImage,
      // Upload-related
      isProfileEmpty,
      showUploadBanner,
      showUploadModal,
      uploadedFile,
      isUploading,
      uploadProgress,
      highlightedFields,
      closeUploadModal,
      handleFileUpload,
      handleDragOver,
      handleDrop,
      uploadAndPopulateProfile,
      // Missing data modal
      showMissingDataModal,
      missingFieldsCount,
      missingFieldsList,
      closeMissingDataModal,
      saveProfileAnyway
    }
  }
}
</script>

<style scoped>
/* Import CV Creator styles */
@import '../cvCreator.css';

.profile-container {
  @apply max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 py-8;
}

.profile-header {
  @apply text-center mb-8;
}

.profile-title {
  @apply text-3xl font-bold text-gray-900 dark:text-white mb-2;
}

.profile-subtitle {
  @apply text-lg text-gray-600 dark:text-gray-300;
}

/* Alert styles */
.alert {
  @apply fixed top-20 right-4 z-50 flex items-center space-x-2 px-4 py-3 rounded-md shadow-lg max-w-md;
}

.alert-success {
  @apply bg-green-50 dark:bg-green-900 text-green-800 dark:text-green-200 border border-green-200 dark:border-green-700;
}

.alert-error {
  @apply bg-red-50 dark:bg-red-900 text-red-800 dark:text-red-200 border border-red-200 dark:border-red-700;
}

/* Modal styles */
.modal-overlay {
  @apply fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50;
}

.modal-content {
  @apply bg-white dark:bg-gray-800 rounded-lg shadow-xl max-w-md w-full mx-4;
}

.modal-header {
  @apply flex justify-between items-center p-6 border-b border-gray-200 dark:border-gray-700;
}

.modal-title {
  @apply text-lg font-semibold text-gray-900 dark:text-white;
}

.modal-close {
  @apply text-gray-400 hover:text-gray-600 dark:hover:text-gray-300;
}

.modal-body {
  @apply p-6 text-center;
}

.modal-icon {
  @apply flex justify-center mb-4;
}

.modal-message {
  @apply text-gray-700 dark:text-gray-300 mb-4;
}

.modal-warning {
  @apply text-sm text-red-600 dark:text-red-400;
}

.modal-footer {
  @apply flex justify-end space-x-3 p-6 border-t border-gray-200 dark:border-gray-700;
}

.btn-cancel {
  @apply px-4 py-2 text-sm font-medium text-gray-700 dark:text-gray-300 bg-white dark:bg-gray-700 border border-gray-300 dark:border-gray-600 rounded-md hover:bg-gray-50 dark:hover:bg-gray-600;
}

.btn-danger {
  @apply px-4 py-2 text-sm font-medium text-white bg-red-600 border border-transparent rounded-md hover:bg-red-700;
}

.btn-clear {
  @apply text-sm text-gray-600 dark:text-gray-300 hover:text-red-600 dark:hover:text-red-400 transition-colors;
}

/* Upload Banner Styles */
.upload-banner {
  @apply bg-gradient-to-r from-orange-50 to-yellow-50 dark:from-orange-900/20 dark:to-yellow-900/20 border border-orange-200 dark:border-orange-700 rounded-lg p-6 mb-6;
}

.upload-banner-content {
  @apply flex items-center space-x-4;
}

.upload-banner-icon {
  @apply flex-shrink-0;
}

.upload-banner-text {
  @apply flex-1;
}

.upload-banner-title {
  @apply text-lg font-semibold text-gray-900 dark:text-white mb-1;
}

.upload-banner-description {
  @apply text-sm text-gray-600 dark:text-gray-300;
}

.upload-banner-actions {
  @apply flex space-x-3;
}

.btn-upload-cv {
  @apply px-4 py-2 bg-orange-600 text-white text-sm font-medium rounded-md hover:bg-orange-700 transition-colors;
}

.btn-skip {
  @apply px-4 py-2 text-gray-600 dark:text-gray-300 text-sm font-medium hover:text-gray-800 dark:hover:text-gray-100 transition-colors;
}

/* Upload Modal Styles */
.upload-modal {
  @apply max-w-2xl;
}

.upload-area {
  @apply border-2 border-dashed border-gray-300 dark:border-gray-600 rounded-lg p-8 text-center hover:border-gray-400 dark:hover:border-gray-500 transition-colors;
}

.upload-placeholder {
  @apply space-y-4;
}

.upload-success {
  @apply space-y-4;
}

.btn-upload-file {
  @apply inline-flex items-center px-4 py-2 bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-200 text-sm font-medium rounded-md hover:bg-gray-200 dark:hover:bg-gray-600 transition-colors cursor-pointer;
}

.upload-progress {
  @apply flex flex-col items-center space-y-3 py-4;
}

.loading-spinner {
  @apply w-8 h-8 border-4 border-gray-200 dark:border-gray-700 border-t-orange-600 rounded-full animate-spin;
}

.btn-upload {
  @apply px-4 py-2 bg-orange-600 text-white text-sm font-medium rounded-md hover:bg-orange-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors;
}

.btn-warning {
  @apply px-4 py-2 text-sm font-medium text-white bg-orange-600 border border-transparent rounded-md hover:bg-orange-700;
}

.btn-save-profile {
  @apply px-4 py-2 bg-orange-600 text-white text-sm font-medium rounded-md hover:bg-orange-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors;
}

.missing-fields-list {
  @apply mt-4 p-4 bg-gray-50 dark:bg-gray-800 rounded-lg;
}

/* Field Highlighting Styles */
.field-needs-review {
  @apply border-2 border-red-500 dark:border-red-400 bg-red-50 dark:bg-red-900/20;
}

.field-needs-review:focus {
  @apply border-red-600 dark:border-red-500 ring-2 ring-red-200 dark:ring-red-800;
}

.review-badge {
  @apply inline-flex items-center px-2 py-1 text-xs font-medium bg-red-100 text-red-800 rounded-md;
}
</style>