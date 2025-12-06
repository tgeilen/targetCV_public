<template>
  <div class="page-container" :class="{ 'dark': isDarkMode }">
    <!-- Header -->
    <header class="app-header">
      <div class="section-container">
        <div class="flex justify-between items-center h-16">
          <div class="flex items-center">
            <a href="/" class="logo-text">cv-tool.com</a>
          </div>
          <div class="flex items-center space-x-4">
            <div v-if="currentUser" class="text-sm text-gray-600 dark:text-gray-300">
              Welcome, {{ currentUser.full_name }}
            </div>
            <button @click="saveDraft" class="btn-secondary">
              Save Draft
            </button>
            <button @click="generateCV" class="btn-primary">
              Generate CV
            </button>
          </div>
        </div>
      </div>
    </header>

    <!-- Main Content -->
    <main class="cv-creator-main">
      <div class="section-container">
        <div class="max-w-6xl mx-auto py-8">
          <h1 class="cv-creator-title">Create Your CV</h1>
          <p class="cv-creator-subtitle">
            {{ isAuthenticated 
              ? 'Select from your saved entries or add new ones to create your CV' 
              : 'Fill in your information to create a professional CV optimized for MBB, IB & PE' 
            }}
          </p>

          <!-- Loading State -->
          <div v-if="isLoading" class="flex justify-center py-8">
            <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
          </div>

          <!-- CV Form -->
          <form v-else @submit.prevent="generateCV" class="cv-form">
            <!-- Personal Information Component -->
            <PersonalInfoFormEnhanced 
              :personal-info="personalInfo"
              :is-authenticated="isAuthenticated"
              :master-personal-info="masterPersonalInfo"
              @update:personal-info="personalInfo = $event"
              @use-master-data="usePersonalInfoFromMaster"
            />

            <!-- Education Component -->
            <EducationFormEnhanced 
              :education-list="educationList"
              :is-authenticated="isAuthenticated"
              :master-education="masterEducation"
              @update:education-list="educationList = $event"
              @add-from-master="addEducationFromMaster"
            />

            <!-- Experience Component -->
            <ExperienceFormEnhanced 
              :experience-list="experienceList"
              :is-authenticated="isAuthenticated"
              :master-experience="masterExperience"
              @update:experience-list="experienceList = $event"
              @add-from-master="addExperienceFromMaster"
            />

            <!-- Activities Component -->
            <ActivitiesFormEnhanced 
              :activities-list="activitiesList"
              :is-authenticated="isAuthenticated"
              :master-activities="masterActivities"
              @update:activities-list="activitiesList = $event"
              @add-from-master="addActivityFromMaster"
            />

            <!-- Skills Component -->
            <SkillCategoriesForm 
              v-if="isAuthenticated"
              :skill-categories="skillCategories"
              :is-authenticated="isAuthenticated"
              :master-skill-categories="masterSkillCategories"
              @update:skill-categories="skillCategories = $event"
              @add-from-master="addSkillCategoryFromMaster"
            />

            <!-- Submit Section -->
            <section class="form-section">
              <div class="flex justify-center space-x-4">
                <button type="button" @click="saveDraft" class="btn-secondary-lg">
                  Save Draft
                </button>
                <button type="submit" class="btn-primary-lg">
                  Generate CV
                </button>
              </div>
            </section>
          </form>
        </div>
      </div>
    </main>

    <!-- Authentication Prompt Modal (for guest users) -->
    <div v-if="showAuthModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white dark:bg-gray-800 rounded-lg p-6 max-w-md mx-4">
        <h3 class="text-lg font-semibold mb-4 text-gray-900 dark:text-white">
          Save Your CV Permanently
        </h3>
        <p class="text-gray-600 dark:text-gray-300 mb-6">
          Create an account to save your CV and access your master database of entries for future CVs.
        </p>
        <div class="flex space-x-3">
          <button @click="redirectToSignup" class="btn-primary flex-1">
            Create Account
          </button>
          <button @click="redirectToLogin" class="btn-secondary flex-1">
            Sign In
          </button>
          <button @click="showAuthModal = false" class="btn-secondary">
            Cancel
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import LatexGenerator from './LatexGenerator.js'
import PersonalInfoFormEnhanced from './components/PersonalInfoFormEnhanced.vue'
import EducationFormEnhanced from './components/EducationFormEnhanced.vue'
import ExperienceFormEnhanced from './components/ExperienceFormEnhanced.vue'
import ActivitiesFormEnhanced from './components/ActivitiesFormEnhanced.vue'
import SkillCategoriesForm from './components/SkillCategoriesForm.vue'

export default {
  name: 'CvCreatorEnhanced',
  components: {
    PersonalInfoFormEnhanced,
    EducationFormEnhanced,
    ExperienceFormEnhanced,
    ActivitiesFormEnhanced,
    SkillCategoriesForm
  },
  setup() {
    const router = useRouter()
    const isDarkMode = ref(false)
    const isLoading = ref(true)
    const isAuthenticated = ref(false)
    const currentUser = ref(null)
    const showAuthModal = ref(false)
    let mediaQuery = null
    const latexGenerator = new LatexGenerator()

    // Master data
    const masterPersonalInfo = ref(null)
    const masterEducation = ref([])
    const masterExperience = ref([])
    const masterActivities = ref([])
    const masterSkillCategories = ref([])

    // CV form data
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

    const skillsList = ref([])

    // CSRF token helper
    const getCSRFToken = () => {
      const meta = document.querySelector('meta[name="csrf-token"]')
      return meta ? meta.getAttribute('content') : null
    }

    // Check authentication status
    const checkAuthStatus = async () => {
      try {
        const response = await fetch('/api/users/current', {
          headers: {
            'Accept': 'application/json'
          }
        })
        
        if (response.ok) {
          const data = await response.json()
          if (data.success) {
            isAuthenticated.value = true
            currentUser.value = data.user
            
            // Pre-populate personal info if available
            if (data.user.personal_info) {
              personalInfo.value = {
                fullName: data.user.personal_info.full_name || '',
                email: data.user.personal_info.email || data.user.email || '',
                phone: data.user.personal_info.phone || '',
                location: data.user.personal_info.location || ''
              }
              masterPersonalInfo.value = data.user.personal_info
            }
            
            return true
          }
        }
        
        isAuthenticated.value = false
        currentUser.value = null
        return false
      } catch (error) {
        console.error('Error checking auth status:', error)
        isAuthenticated.value = false
        currentUser.value = null
        return false
      }
    }

    // Fetch master data for authenticated users
    const fetchMasterData = async () => {
      if (!isAuthenticated.value) return

      try {
        // Fetch master education
        const eduResponse = await fetch('/api/master_education_entries', {
          headers: { 'Accept': 'application/json' }
        })
        if (eduResponse.ok) {
          const eduData = await eduResponse.json()
          if (eduData.success) {
            masterEducation.value = eduData.master_education_entries
          }
        }

        // Fetch master experience
        const expResponse = await fetch('/api/master_experience_entries', {
          headers: { 'Accept': 'application/json' }
        })
        if (expResponse.ok) {
          const expData = await expResponse.json()
          if (expData.success) {
            masterExperience.value = expData.master_experience_entries
          }
        }

        // Fetch master activities
        const actResponse = await fetch('/api/master_activities', {
          headers: { 'Accept': 'application/json' }
        })
        if (actResponse.ok) {
          const actData = await actResponse.json()
          if (actData.success) {
            masterActivities.value = actData.master_activities
          }
        }

        // Fetch master skills
        const skillsResponse = await fetch('/api/master_skills', {
          headers: { 'Accept': 'application/json' }
        })
        if (skillsResponse.ok) {
          const skillsData = await skillsResponse.json()
          if (skillsData.success) {
            masterSkills.value = skillsData.master_skills
          }
        }

        // Fetch master skill categories
        const skillCategoriesResponse = await fetch('/api/master_skill_categories', {
          headers: { 'Accept': 'application/json' }
        })
        if (skillCategoriesResponse.ok) {
          const skillCategoriesData = await skillCategoriesResponse.json()
          if (skillCategoriesData.success) {
            masterSkillCategories.value = skillCategoriesData.master_skill_categories
          }
        }
      } catch (error) {
        console.error('Error fetching master data:', error)
      }
    }

    // Initialize the component
    const initialize = async () => {
      isLoading.value = true
      
      // Set up dark mode
      mediaQuery = window.matchMedia('(prefers-color-scheme: dark)')
      isDarkMode.value = mediaQuery.matches
      mediaQuery.addEventListener('change', (e) => {
        isDarkMode.value = e.matches
      })

      // Check authentication and fetch data
      const isAuth = await checkAuthStatus()
      if (isAuth) {
        await fetchMasterData()
      } else {
        // Load draft from localStorage for guest users
        loadDraft()
      }
      
      isLoading.value = false
    }

    // Use personal info from master data
    const usePersonalInfoFromMaster = () => {
      if (masterPersonalInfo.value) {
        personalInfo.value = {
          fullName: masterPersonalInfo.value.full_name || '',
          email: masterPersonalInfo.value.email || currentUser.value?.email || '',
          phone: masterPersonalInfo.value.phone || '',
          location: masterPersonalInfo.value.location || ''
        }
      }
    }

    // Add entries from master data
    const addEducationFromMaster = (masterEntry) => {
      const newEntry = {
        institution: masterEntry.institution || '',
        location: masterEntry.location || '',
        startMonth: masterEntry.start_month || '',
        startYear: masterEntry.start_year || '',
        endMonth: masterEntry.end_month || '',
        endYear: masterEntry.end_year || '',
        programName: masterEntry.program_name || '',
        programType: masterEntry.program_type || '',
        gpa: masterEntry.gpa || '',
        bulletPoints: Array.isArray(masterEntry.base_bullet_points) 
          ? masterEntry.base_bullet_points.filter(point => point.trim())
          : [''],
        isCurrent: masterEntry.is_current || false,
        masterId: masterEntry.id
      }
      
      educationList.value.push(newEntry)
    }

    const addExperienceFromMaster = (masterEntry) => {
      const newEntry = {
        jobTitle: masterEntry.job_title || '',
        company: masterEntry.company || '',
        startMonth: masterEntry.start_month || '',
        startYear: masterEntry.start_year || '',
        endMonth: masterEntry.end_month || '',
        endYear: masterEntry.end_year || '',
        location: masterEntry.location || '',
        companyDescription: masterEntry.company_description || '',
        bulletPoints: Array.isArray(masterEntry.base_bullet_points) 
          ? masterEntry.base_bullet_points.filter(point => point.trim())
          : [''],
        isCurrent: masterEntry.is_current || false,
        masterId: masterEntry.id
      }
      
      experienceList.value.push(newEntry)
    }

    const addActivityFromMaster = (masterEntry) => {
      const newEntry = {
        organization: masterEntry.organization || '',
        role: masterEntry.role || '',
        startMonth: masterEntry.start_month || '',
        startYear: masterEntry.start_year || '',
        endMonth: masterEntry.end_month || '',
        endYear: masterEntry.end_year || '',
        bulletPoints: Array.isArray(masterEntry.base_bullet_points) 
          ? masterEntry.base_bullet_points.filter(point => point.trim())
          : [''],
        isCurrent: masterEntry.is_current || false,
        masterId: masterEntry.id
      }
      
      activitiesList.value.push(newEntry)
    }

    const addSkillCategoryFromMaster = (masterCategory) => {
      const newCategory = {
        name: masterCategory.name || '',
        content: masterCategory.content || '',
        masterId: masterCategory.id
      }
      
      skillCategories.value.push(newCategory)
    }

    const addSkillFromMaster = (masterEntry) => {
      const newEntry = {
        name: masterEntry.name || '',
        category: masterEntry.category || '',
        proficiencyLevel: masterEntry.proficiency_level || '',
        contextUsed: masterEntry.context_used || [],
        masterId: masterEntry.id
      }
      
      skillsList.value.push(newEntry)
    }

    // Save draft
    const saveDraft = async () => {
      if (isAuthenticated.value) {
        // Save to database for authenticated users
        try {
          const response = await fetch('/cv/save_draft', {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              'X-CSRF-Token': getCSRFToken()
            },
            body: JSON.stringify({
              personal_info: personalInfo.value,
              education_list: educationList.value,
              experience_list: experienceList.value,
              activities_list: activitiesList.value,
              skills_list: skillsList.value
            })
          })
          
          const data = await response.json()
          if (data.success) {
            alert('Draft saved to your account!')
          } else {
            alert('Error saving draft: ' + data.message)
          }
        } catch (error) {
          console.error('Error saving draft:', error)
          alert('Error saving draft')
        }
      } else {
        // Save to localStorage for guest users
        const draftData = {
          personalInfo: personalInfo.value,
          educationList: educationList.value,
          experienceList: experienceList.value,
          activitiesList: activitiesList.value
        }
        localStorage.setItem('cvDraft', JSON.stringify(draftData))
        showAuthModal.value = true
      }
    }

    // Load draft from localStorage (for guest users)
    const loadDraft = () => {
      const savedDraft = localStorage.getItem('cvDraft')
      if (savedDraft) {
        try {
          const draftData = JSON.parse(savedDraft)
          personalInfo.value = draftData.personalInfo || personalInfo.value
          educationList.value = draftData.educationList || educationList.value
          experienceList.value = draftData.experienceList || experienceList.value
          activitiesList.value = draftData.activitiesList || activitiesList.value
        } catch (error) {
          console.error('Error loading draft:', error)
        }
      }
    }

    // Generate CV
    const generateCV = () => {
      const cvData = {
        personalInfo: personalInfo.value,
        educationList: educationList.value,
        experienceList: experienceList.value,
        activitiesList: activitiesList.value,
        skillsList: skillsList.value
      }
      
      try {
        const latexOutput = latexGenerator.generateLatex(cvData)
        console.log('Generated LaTeX:', latexOutput)
        
        // Create a downloadable .tex file
        const blob = new Blob([latexOutput], { type: 'text/plain' })
        const url = URL.createObjectURL(blob)
        const a = document.createElement('a')
        a.href = url
        a.download = `${personalInfo.value.fullName || 'CV'}.tex`
        document.body.appendChild(a)
        a.click()
        document.body.removeChild(a)
        URL.revokeObjectURL(url)
        
        alert('CV LaTeX file has been generated and downloaded!')
      } catch (error) {
        console.error('Error generating CV:', error)
        alert('Error generating CV. Please check the console for details.')
      }
    }

    // Navigation helpers
    const redirectToSignup = () => {
      router.push('/signup')
    }

    const redirectToLogin = () => {
      router.push('/login')
    }

    // Lifecycle
    onMounted(initialize)

    onUnmounted(() => {
      if (mediaQuery) {
        mediaQuery.removeEventListener('change', (e) => {
          isDarkMode.value = e.matches
        })
      }
    })

    return {
      isDarkMode,
      isLoading,
      isAuthenticated,
      currentUser,
      showAuthModal,
      masterPersonalInfo,
      masterEducation,
      masterExperience,
      masterActivities,
      masterSkills,
      personalInfo,
      educationList,
      experienceList,
      activitiesList,
      skillCategories,
      skillsList,
      usePersonalInfoFromMaster,
      addEducationFromMaster,
      addExperienceFromMaster,
      addActivityFromMaster,
      addSkillCategoryFromMaster,
      addSkillFromMaster,
      saveDraft,
      generateCV,
      redirectToSignup,
      redirectToLogin
    }
  }
}
</script>

<style scoped>
/* Additional styles for the enhanced components */
.master-data-section {
  @apply bg-blue-50 dark:bg-blue-900/20 border border-blue-200 dark:border-blue-800 rounded-lg p-4 mb-6;
}

.master-entry-card {
  @apply bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-600 rounded-lg p-4 hover:shadow-md transition-shadow cursor-pointer;
}

.master-entry-card:hover {
  @apply border-blue-300 dark:border-blue-600;
}

.master-entry-title {
  @apply font-semibold text-gray-900 dark:text-white text-sm;
}

.master-entry-subtitle {
  @apply text-gray-600 dark:text-gray-300 text-xs;
}

.add-from-master-btn {
  @apply bg-blue-100 dark:bg-blue-900/30 text-orange-500 dark:text-blue-300 border border-blue-300 dark:border-blue-600 rounded-lg px-3 py-2 text-sm font-medium hover:bg-blue-200 dark:hover:bg-blue-900/50 transition-colors;
}
</style>