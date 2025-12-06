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
        <div class="max-w-4xl mx-auto py-8">
          <h1 class="cv-creator-title">Create Your CV</h1>
          <p class="cv-creator-subtitle">Fill in your information to create a professional CV optimized for MBB, IB & PE</p>

          <form @submit.prevent="generateCV" class="cv-form">
            <!-- Personal Information Component -->
            <PersonalInfoForm 
              :personal-info="personalInfo"
              @update:personal-info="personalInfo = $event"
            />

            <!-- Education Component -->
            <EducationForm 
              :education-list="educationList"
              @update:education-list="educationList = $event"
            />

            <!-- Experience Component -->
            <ExperienceForm 
              :experience-list="experienceList"
              @update:experience-list="experienceList = $event"
            />

            <!-- Activities Component -->
            <ActivitiesForm 
              :activities-list="activitiesList"
              @update:activities-list="activitiesList = $event"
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
  </div>
</template>

<script>
import { ref, onMounted, onUnmounted } from 'vue'
import LatexGenerator from './LatexGenerator.js'
import PersonalInfoForm from './components/PersonalInfoForm.vue'
import EducationForm from './components/EducationForm.vue'
import ExperienceForm from './components/ExperienceForm.vue'
import ActivitiesForm from './components/ActivitiesForm.vue'

export default {
  name: 'CvCreator',
  components: {
    PersonalInfoForm,
    EducationForm,
    ExperienceForm,
    ActivitiesForm
  },
  setup() {
    const isDarkMode = ref(false)
    let mediaQuery = null
    const latexGenerator = new LatexGenerator()

    // Personal Information
    const personalInfo = ref({
      fullName: '',
      email: '',
      phone: '',
      location: ''
    })

    // Education List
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

    // Experience List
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

    // Activities List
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

    // Function to update dark mode based on system preference
    const updateDarkMode = (e) => {
      isDarkMode.value = e.matches
    }

    // Set up system preference listener
    onMounted(() => {
      // Create media query for dark mode preference
      mediaQuery = window.matchMedia('(prefers-color-scheme: dark)')
      
      // Set initial state based on system preference
      isDarkMode.value = mediaQuery.matches
      
      // Listen for changes to system preference
      mediaQuery.addEventListener('change', updateDarkMode)

      // Load saved draft if exists
      loadDraft()
    })

    // Clean up event listener
    onUnmounted(() => {
      if (mediaQuery) {
        mediaQuery.removeEventListener('change', updateDarkMode)
      }
    })

    // Save draft to localStorage
    const saveDraft = () => {
      const draftData = {
        personalInfo: personalInfo.value,
        educationList: educationList.value,
        experienceList: experienceList.value,
        activitiesList: activitiesList.value
      }
      localStorage.setItem('cvDraft', JSON.stringify(draftData))
      alert('Draft saved successfully!')
    }

    // Load draft from localStorage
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
        activitiesList: activitiesList.value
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

    return {
      isDarkMode,
      personalInfo,
      educationList,
      experienceList,
      activitiesList,
      saveDraft,
      generateCV
    }
  }
}
</script>