<template>
  <div class="min-h-screen bg-gray-50 dark:bg-gray-900" :class="{ 'dark': isDarkMode }">
    <!-- Header -->
    <header class="bg-white dark:bg-gray-800 border-b border-gray-200 dark:border-gray-700">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="flex justify-between items-center h-16">
          <div class="flex items-center">
            <router-link to="/" class="no-underline flex items-center">
              <img :src="logoImage" alt="cv-tool.com Logo" class="h-8 w-auto" />
            </router-link>
          </div>
          <div class="flex items-center space-x-4">
            <router-link to="/profile" class="text-orange-600 dark:text-orange-400 hover:text-orange-700 dark:hover:text-orange-500 font-medium">
              Profile
            </router-link>
            <button @click="handleLogout" class="text-sm text-gray-600 dark:text-gray-300 hover:text-red-600 dark:hover:text-red-400">
              Logout
            </button>
          </div>
        </div>
      </div>
    </header>

    <!-- Main Content -->
    <main class="flex-1 py-8">
      <div class="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8">
        <!-- Loading State -->
        <div v-if="isLoading" class="flex flex-col items-center justify-center py-16">
          <div class="w-8 h-8 border-4 border-orange-200 border-t-orange-600 rounded-full animate-spin mb-4"></div>
          <p class="text-gray-600 dark:text-gray-400">Loading your profile data...</p>
        </div>

        <!-- Error State -->
        <div v-else-if="error" class="flex flex-col items-center justify-center py-16">
          <svg class="w-12 h-12 text-red-500 mb-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
          </svg>
          <h3 class="text-xl font-semibold text-gray-900 dark:text-white mb-2">Failed to load profile data</h3>
          <p class="text-gray-600 dark:text-gray-400 mb-4">{{ error }}</p>
          <button @click="fetchMasterData" class="px-4 py-2 bg-orange-600 text-white rounded-md hover:bg-orange-700">
            Try Again
          </button>
        </div>

        <!-- CV Creation Wizard -->
        <div v-else class="bg-white dark:bg-gray-800 rounded-lg shadow-lg p-8">
          <!-- Step 1: Choice Screen -->
          <div v-if="wizardStep === 'choice'">
            <div class="text-center mb-8">
              <h1 class="text-3xl font-bold text-gray-900 dark:text-white mb-4">Create New CV</h1>
              <p class="text-lg text-gray-600 dark:text-gray-400">Choose how you'd like to create your CV</p>
            </div>

            <div class="grid grid-cols-1 md:grid-cols-2 gap-8 max-w-4xl mx-auto">
              <!-- Upload CV Option -->
              <div 
                @click="selectPath('upload')"
                class="cursor-pointer group border-2 border-gray-200 dark:border-gray-600 rounded-xl p-8 hover:border-orange-500 dark:hover:border-orange-400 hover:shadow-lg transition-all duration-200"
              >
                <div class="text-center">
                  <div class="w-16 h-16 mx-auto mb-4 bg-orange-100 dark:bg-orange-900/30 rounded-full flex items-center justify-center group-hover:bg-orange-200 dark:group-hover:bg-orange-900/50 transition-colors">
                    <svg class="w-8 h-8 text-orange-600 dark:text-orange-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 16a4 4 0 01-.88-7.903A5 5 0 1115.9 6L16 6a5 5 0 011 9.9M15 13l-3-3m0 0l-3 3m3-3v12"></path>
                    </svg>
                  </div>
                  <h3 class="text-xl font-semibold text-gray-900 dark:text-white mb-2">Upload Existing CV</h3>
                  <p class="text-gray-600 dark:text-gray-400">Upload your current CV and we'll extract the information automatically</p>
                </div>
              </div>

              <!-- Build from Profile Option -->
              <div 
                @click="selectPath('profile')"
                class="cursor-pointer group border-2 border-gray-200 dark:border-gray-600 rounded-xl p-8 hover:border-orange-500 dark:hover:border-orange-400 hover:shadow-lg transition-all duration-200"
              >
                <div class="text-center">
                  <div class="w-16 h-16 mx-auto mb-4 bg-orange-100 dark:bg-orange-900/30 rounded-full flex items-center justify-center group-hover:bg-orange-200 dark:group-hover:bg-orange-900/50 transition-colors">
                    <svg class="w-8 h-8 text-orange-600 dark:text-orange-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"></path>
                    </svg>
                  </div>
                  <h3 class="text-xl font-semibold text-gray-900 dark:text-white mb-2">Build from Profile</h3>
                  <p class="text-gray-600 dark:text-gray-400">Select from your saved profile information to create a targeted CV</p>
                </div>
              </div>
            </div>
          </div>

          <!-- Step 2: CV Metadata Form -->
          <div v-else-if="wizardStep === 'metadata'">
            <div class="mb-8">
              <button @click="goBack" class="flex items-center text-gray-600 dark:text-gray-400 hover:text-gray-900 dark:hover:text-white mb-4">
                <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7"></path>
                </svg>
                Back
              </button>
              <h1 class="text-2xl font-bold text-gray-900 dark:text-white mb-2">CV Information</h1>
              <p class="text-gray-600 dark:text-gray-400">Tell us about this CV</p>
            </div>

            <div class="bg-gray-50 dark:bg-gray-700 rounded-lg p-6 space-y-6">
              <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                <div>
                  <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">CV Title</label>
                  <input 
                    v-model="cvDetails.title" 
                    type="text" 
                    placeholder="e.g., Data Scientist CV - Google Application"
                    class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-md shadow-sm focus:outline-none focus:ring-orange-500 focus:border-orange-500 bg-white dark:bg-gray-800 text-gray-900 dark:text-white"
                  />
                </div>
                <div>
                  <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">Target Role</label>
                  <input 
                    v-model="cvDetails.target_role" 
                    type="text" 
                    placeholder="e.g., Data Scientist"
                    class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-md shadow-sm focus:outline-none focus:ring-orange-500 focus:border-orange-500 bg-white dark:bg-gray-800 text-gray-900 dark:text-white"
                  />
                </div>
                <div>
                  <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">Target Company (Optional)</label>
                  <input 
                    v-model="cvDetails.target_company" 
                    type="text" 
                    placeholder="e.g., Google"
                    class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-md shadow-sm focus:outline-none focus:ring-orange-500 focus:border-orange-500 bg-white dark:bg-gray-800 text-gray-900 dark:text-white"
                  />
                </div>
                <div>
                  <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">Description (Optional)</label>
                  <input 
                    v-model="cvDetails.description" 
                    type="text" 
                    placeholder="Brief description of this CV"
                    class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-md shadow-sm focus:outline-none focus:ring-orange-500 focus:border-orange-500 bg-white dark:bg-gray-800 text-gray-900 dark:text-white"
                  />
                </div>
              </div>
            </div>

            <div class="flex justify-end mt-8">
              <button 
                @click="proceedToNextStep" 
                :disabled="!hasValidForm"
                class="px-6 py-2 bg-orange-600 text-white rounded-md hover:bg-orange-700 disabled:opacity-50 disabled:cursor-not-allowed"
              >
                Continue
              </button>
            </div>
          </div>

          <!-- Step 3: Upload Screen -->
          <div v-else-if="wizardStep === 'upload'">
            <div class="mb-8">
              <button @click="goBack" class="flex items-center text-gray-600 dark:text-gray-400 hover:text-gray-900 dark:hover:text-white mb-4">
                <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7"></path>
                </svg>
                Back
              </button>
              <h1 class="text-2xl font-bold text-gray-900 dark:text-white mb-2">Upload Your CV</h1>
              <p class="text-gray-600 dark:text-gray-400">Upload your existing CV and we'll extract the information automatically</p>
            </div>

            <!-- File Upload Area -->
            <div 
              @dragover="handleDragOver"
              @drop="handleDrop"
              class="border-2 border-dashed border-gray-300 dark:border-gray-600 rounded-lg p-12 text-center hover:border-orange-500 dark:hover:border-orange-400 transition-colors"
            >
              <div v-if="!uploadedFile" class="space-y-4">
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
                  id="cv-upload"
                />
                <label for="cv-upload" class="inline-block px-6 py-2 bg-orange-600 text-white rounded-md hover:bg-orange-700 cursor-pointer">
                  Choose File
                </label>
              </div>

              <div v-else class="space-y-4">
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

            <!-- Upload Button -->
            <div v-if="uploadedFile" class="flex justify-center mt-8">
              <button 
                @click="uploadAndCreateCV" 
                :disabled="isUploading"
                class="px-8 py-3 bg-orange-600 text-white rounded-md hover:bg-orange-700 disabled:opacity-50 disabled:cursor-not-allowed flex items-center space-x-2"
              >
                <span v-if="isUploading" class="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin"></span>
                <span>{{ isUploading ? 'Processing...' : 'Create CV from Upload' }}</span>
              </button>
            </div>

            <!-- Upload Progress -->
            <div v-if="isUploading" class="mt-6 text-center">
              <p class="text-gray-600 dark:text-gray-400">{{ uploadProgress }}</p>
              <p class="text-sm text-gray-500 dark:text-gray-500 mt-2">This may take 10-15 seconds</p>
            </div>
          </div>

          <!-- Step 4: Profile Selection Screen -->
          <div v-else-if="wizardStep === 'selection'">
            <div class="mb-8">
              <button @click="goBack" class="flex items-center text-gray-600 dark:text-gray-400 hover:text-gray-900 dark:hover:text-white mb-4">
                <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7"></path>
                </svg>
                Back
              </button>
              <h1 class="text-2xl font-bold text-gray-900 dark:text-white mb-2">Select Profile Information</h1>
              <p class="text-gray-600 dark:text-gray-400">Choose which information from your profile to include in this CV</p>
            </div>

            <!-- Education Section -->
            <div class="mb-6">
              <h2 class="text-lg font-semibold text-gray-900 dark:text-white mb-3">Education</h2>
              <div v-if="masterData.education && masterData.education.length > 0" class="space-y-4">
                <div 
                  v-for="education in masterData.education" 
                  :key="education.id"
                  class="border rounded-lg p-4 hover:shadow-md transition-shadow duration-200"
                  :class="selectedEntries.education_ids.includes(education.id) ? 'border-orange-500 dark:border-orange-400 bg-orange-50 dark:bg-orange-900/30' : 'border-gray-200 dark:border-gray-600'"
                >
                  <div class="flex items-start">
                    <input 
                      type="checkbox" 
                      :value="education.id"
                      v-model="selectedEntries.education_ids"
                      class="w-4 h-4 text-orange-600 border-gray-300 dark:border-gray-600 rounded focus:ring-orange-500 mr-4 mt-1"
                    />
                    <div class="flex-1">
                      <h3 class="text-lg font-medium text-gray-900 dark:text-white mb-1">{{ education.program_name || 'Program' }}</h3>
                      <p class="text-sm text-gray-600 dark:text-gray-400 mb-2">{{ education.institution }} • {{ education.location }}</p>
                      <p class="text-sm text-gray-600 dark:text-gray-400 mb-2">
                        {{ education.start_year }} - {{ education.is_current ? 'Present' : education.end_year }}
                      </p>
                      <div v-if="education.base_bullet_points && education.base_bullet_points.length > 0">
                        <p class="text-sm text-gray-600 dark:text-gray-400 mb-2">Key achievements:</p>
                        <ul class="list-disc list-inside text-sm text-gray-700 dark:text-gray-300 space-y-1">
                          <li v-for="point in education.base_bullet_points.slice(0, 2)" :key="point">{{ point }}</li>
                          <li v-if="education.base_bullet_points.length > 2" class="text-gray-500 dark:text-gray-400 italic">
                            ... and {{ education.base_bullet_points.length - 2 }} more
                          </li>
                        </ul>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
              <div v-else class="text-center py-8">
                <p class="text-gray-500 dark:text-gray-400 italic">No education entries found in your profile</p>
              </div>
            </div>

            <!-- Experience Section -->
            <div class="mb-6">
              <h2 class="text-lg font-semibold text-gray-900 dark:text-white mb-3">Professional Experience</h2>
              <div v-if="masterData.experience && masterData.experience.length > 0" class="space-y-4">
                <div 
                  v-for="experience in masterData.experience" 
                  :key="experience.id"
                  class="border rounded-lg p-4 hover:shadow-md transition-shadow duration-200"
                  :class="selectedEntries.experience_ids.includes(experience.id) ? 'border-orange-500 dark:border-orange-400 bg-orange-50 dark:bg-orange-900/30' : 'border-gray-200 dark:border-gray-600'"
                >
                  <div class="flex items-start">
                    <input 
                      type="checkbox" 
                      :value="experience.id"
                      v-model="selectedEntries.experience_ids"
                      class="w-4 h-4 text-orange-600 border-gray-300 dark:border-gray-600 rounded focus:ring-orange-500 mr-4 mt-1"
                    />
                    <div class="flex-1">
                      <h3 class="text-lg font-medium text-gray-900 dark:text-white mb-1">{{ experience.job_title }}</h3>
                      <p class="text-sm text-gray-600 dark:text-gray-400 mb-2">{{ experience.company }} • {{ experience.location }}</p>
                      <p class="text-sm text-gray-600 dark:text-gray-400 mb-2">
                        {{ experience.start_year }} - {{ experience.is_current ? 'Present' : experience.end_year }}
                      </p>
                      <div v-if="experience.base_bullet_points && experience.base_bullet_points.length > 0">
                        <p class="text-sm text-gray-600 dark:text-gray-400 mb-2">Key achievements:</p>
                        <ul class="list-disc list-inside text-sm text-gray-700 dark:text-gray-300 space-y-1">
                          <li v-for="point in experience.base_bullet_points.slice(0, 2)" :key="point">{{ point }}</li>
                          <li v-if="experience.base_bullet_points.length > 2" class="text-gray-500 dark:text-gray-400 italic">
                            ... and {{ experience.base_bullet_points.length - 2 }} more
                          </li>
                        </ul>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
              <div v-else class="text-center py-8">
                <p class="text-gray-500 dark:text-gray-400 italic">No experience entries found in your profile</p>
              </div>
            </div>

            <!-- Activities Section -->
            <div class="mb-6">
              <h2 class="text-lg font-semibold text-gray-900 dark:text-white mb-3">Activities & Leadership</h2>
              <div v-if="masterData.activities && masterData.activities.length > 0" class="space-y-4">
                <div 
                  v-for="activity in masterData.activities" 
                  :key="activity.id"
                  class="border rounded-lg p-4 hover:shadow-md transition-shadow duration-200"
                  :class="selectedEntries.activity_ids.includes(activity.id) ? 'border-orange-500 dark:border-orange-400 bg-orange-50 dark:bg-orange-900/30' : 'border-gray-200 dark:border-gray-600'"
                >
                  <div class="flex items-start">
                    <input 
                      type="checkbox" 
                      :value="activity.id"
                      v-model="selectedEntries.activity_ids"
                      class="w-4 h-4 text-orange-600 border-gray-300 dark:border-gray-600 rounded focus:ring-orange-500 mr-4 mt-1"
                    />
                    <div class="flex-1">
                      <h3 class="text-lg font-medium text-gray-900 dark:text-white mb-1">{{ activity.role || activity.organization }}</h3>
                      <p class="text-sm text-gray-600 dark:text-gray-400 mb-2">{{ activity.organization }} • {{ activity.activity_type }}</p>
                      <p class="text-sm text-gray-600 dark:text-gray-400 mb-2">
                        {{ activity.start_year }} - {{ activity.is_current ? 'Present' : activity.end_year }}
                      </p>
                      <div v-if="activity.base_bullet_points && activity.base_bullet_points.length > 0">
                        <p class="text-sm text-gray-600 dark:text-gray-400 mb-2">Key achievements:</p>
                        <ul class="list-disc list-inside text-sm text-gray-700 dark:text-gray-300 space-y-1">
                          <li v-for="point in activity.base_bullet_points.slice(0, 2)" :key="point">{{ point }}</li>
                          <li v-if="activity.base_bullet_points.length > 2" class="text-gray-500 dark:text-gray-400 italic">
                            ... and {{ activity.base_bullet_points.length - 2 }} more
                          </li>
                        </ul>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
              <div v-else class="text-center py-8">
                <p class="text-gray-500 dark:text-gray-400 italic">No activities found in your profile</p>
              </div>
            </div>

            <!-- Footer Actions -->
            <div class="flex justify-between items-center p-6 border-t border-gray-200 dark:border-gray-700 bg-gray-50 dark:bg-gray-700 rounded-b-lg">
              <div class="flex space-x-3">
                <div class="w-8 h-8 rounded-full flex items-center justify-center text-sm font-medium border-2 transition-all duration-200 bg-green-600 border-green-600 text-white">1</div>
                <div class="w-8 h-8 rounded-full flex items-center justify-center text-sm font-medium border-2 transition-all duration-200 bg-green-600 border-green-600 text-white">2</div>
              </div>
              
              <div class="flex justify-center">
                <span class="text-gray-700 dark:text-gray-300 mb-1">Select your profile data, then create your CV</span>
              </div>
              
              <div class="flex justify-end">
                <button @click="createCV" :disabled="isCreating || !hasValidForm" class="px-6 py-2 bg-orange-600 text-white rounded-md hover:bg-orange-700 disabled:opacity-50 disabled:cursor-not-allowed flex items-center space-x-2">
                  <span v-if="isCreating" class="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin"></span>
                  <span>{{ isCreating ? 'Creating...' : 'Create CV' }}</span>
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </main>
  </div>
</template>

<script>
import { ref, onMounted, computed } from 'vue'
import { useRouter } from 'vue-router'
import logoImage from '../assets/icons/cv-tool.png'

export default {
  name: 'CvCreationWizard',
  setup() {
    const router = useRouter()
    const isDarkMode = ref(false)
    const isLoading = ref(true)
    const isCreating = ref(false)
    const error = ref(null)
    
    // Wizard step management
    const wizardStep = ref('choice') // 'choice', 'metadata', 'upload', 'selection'
    const selectedPath = ref(null) // 'upload' or 'profile'
    
    const masterData = ref({
      education: [],
      experience: [],
      activities: [],
      skills: []
    })

    const cvDetails = ref({
      title: '',
      description: '',
      target_role: '',
      target_company: ''
    })

    const selectedEntries = ref({
      education_ids: [],
      experience_ids: [],
      activity_ids: [],
      skill_ids: []
    })

    // Upload-related state
    const uploadedFile = ref(null)
    const isUploading = ref(false)
    const uploadProgress = ref('')

    // CSRF token helper
    const getCSRFToken = () => {
      const meta = document.querySelector('meta[name="csrf-token"]')
      return meta ? meta.getAttribute('content') : null
    }

    // Computed property to check if form is valid
    const hasValidForm = computed(() => {
      return cvDetails.value.title.trim().length > 0 && 
             cvDetails.value.target_role.trim().length > 0
    })

    // Wizard navigation methods
    const selectPath = (path) => {
      selectedPath.value = path
      wizardStep.value = 'metadata'
    }

    const goBack = () => {
      if (wizardStep.value === 'metadata') {
        wizardStep.value = 'choice'
        selectedPath.value = null
      } else if (wizardStep.value === 'upload') {
        wizardStep.value = 'metadata'
      } else if (wizardStep.value === 'selection') {
        wizardStep.value = 'metadata'
      }
    }

    const proceedToNextStep = () => {
      if (wizardStep.value === 'metadata') {
        if (selectedPath.value === 'upload') {
          wizardStep.value = 'upload'
        } else if (selectedPath.value === 'profile') {
          wizardStep.value = 'selection'
          fetchMasterData()
        }
      }
    }

    // Fetch master data from API
    const fetchMasterData = async () => {
      try {
        isLoading.value = true
        error.value = null

        const response = await fetch('/api/master_data/all', {
          headers: {
            'Accept': 'application/json',
            'X-CSRF-Token': getCSRFToken()
          }
        })

        const data = await response.json()

        if (data.success) {
          // Fix: Access data.data instead of data.master_data
          masterData.value = data.data
          
          // Pre-select all entries by default
          selectedEntries.value.education_ids = data.data.education.map(e => e.id)
          selectedEntries.value.experience_ids = data.data.experience.map(e => e.id)
          selectedEntries.value.activity_ids = data.data.activities.map(e => e.id)
          selectedEntries.value.skill_ids = data.data.skills.map(e => e.id)
        } else {
          error.value = data.message || 'Failed to load profile data'
        }
      } catch (err) {
        console.error('Error fetching master data:', err)
        error.value = 'Failed to connect to server. Please check your connection.'
      } finally {
        isLoading.value = false
      }
    }

    // Handle file upload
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
      const file = event.dataTransfer.files[0]
      if (file) {
        uploadedFile.value = file
      }
    }

    // Upload CV and create from parsed data
    const uploadAndCreateCV = async () => {
      if (!uploadedFile.value || !hasValidForm.value) return

      try {
        isUploading.value = true
        uploadProgress.value = 'Preparing upload...'

        const formData = new FormData()
        formData.append('file', uploadedFile.value)
        formData.append('cv[title]', cvDetails.value.title)
        formData.append('cv[description]', cvDetails.value.description)
        formData.append('cv[target_role]', cvDetails.value.target_role)
        formData.append('cv[target_company]', cvDetails.value.target_company)

        uploadProgress.value = 'Uploading file...'

        const response = await fetch('/api/cvs/create_from_upload', {
          method: 'POST',
          headers: {
            'Accept': 'application/json',
            'X-CSRF-Token': getCSRFToken()
          },
          body: formData
        })

        uploadProgress.value = 'Processing your CV...'

        const data = await response.json()

        if (data.success) {
          uploadProgress.value = 'CV created successfully!'
          // Redirect to CV editor with the new CV
          router.push(`/cv-creator/${data.cv.id}`)
        } else {
          if (data.require_auth) {
            router.push('/login')
          } else {
            error.value = data.message || 'Failed to create CV from upload'
          }
        }
      } catch (err) {
        console.error('Error uploading CV:', err)
        error.value = 'Failed to upload CV. Please try again.'
      } finally {
        isUploading.value = false
        uploadProgress.value = ''
      }
    }

    // Create CV from selected master data
    const createCV = async () => {
      if (!hasValidForm.value) return

      try {
        isCreating.value = true

        const response = await fetch('/api/cvs/create_from_master', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'X-CSRF-Token': getCSRFToken()
          },
          body: JSON.stringify({
            cv: cvDetails.value,
            selected_entries: selectedEntries.value
          })
        })

        const data = await response.json()

        if (data.success) {
          // Redirect to CV editor with the new CV
          router.push(`/cv-creator/${data.cv.id}`)
        } else {
          if (data.require_auth) {
            router.push('/login')
          } else {
            error.value = data.message || 'Failed to create CV'
          }
        }
      } catch (err) {
        console.error('Error creating CV:', err)
        error.value = 'Failed to create CV. Please try again.'
      } finally {
        isCreating.value = false
      }
    }

    // Handle logout
    const handleLogout = async () => {
      try {
        await fetch('/logout', {
          method: 'DELETE',
          headers: {
            'X-CSRF-Token': getCSRFToken(),
            'Accept': 'application/json'
          }
        })
        router.push('/')
      } catch (error) {
        console.error('Error during logout:', error)
      }
    }

    // Initialize on mount
    onMounted(() => {
      // Start with choice screen instead of loading master data
      isLoading.value = false
    })

    return {
      isDarkMode,
      isLoading,
      isCreating,
      error,
      wizardStep,
      selectedPath,
      masterData,
      cvDetails,
      selectedEntries,
      hasValidForm,
      uploadedFile,
      isUploading,
      uploadProgress,
      selectPath,
      goBack,
      proceedToNextStep,
      handleFileUpload,
      handleDragOver,
      handleDrop,
      uploadAndCreateCV,
      fetchMasterData,
      createCV,
      handleLogout,
      logoImage
    }
  }
}
</script>

<style scoped>
/* Component styles handled by Tailwind classes in template */
</style>