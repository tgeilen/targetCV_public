<template>
  <div class="page-container" :class="{ 'dark': isDarkMode }">
    <!-- Header -->
    <header class="app-header">
      <div class="section-container">
        <div class="flex justify-between items-center h-16">
          <div class="flex items-center">
            <router-link to="/" class="logo-link flex items-center">
              <img :src="logoImage" alt="cv-tool.com Logo" class="h-8 w-auto" />
            </router-link>
          </div>
          <div class="flex items-center">
            <!-- Not authenticated - show login link and create button -->
            <div v-if="!isAuthenticated" class="flex items-center space-x-4">
              <router-link to="/login" class="text-sm text-gray-600 dark:text-gray-300 hover:text-orange-600 dark:hover:text-orange-400">
                Log in
              </router-link>
              <button @click="createForFree" class="btn-primary">
                Create for Free
              </button>
            </div>
            <!-- Authenticated - show user dropdown -->
            <div v-else class="flex items-center space-x-4">
              <button @click="createForFree" class="btn-primary">
                Create CV
              </button>
              <!-- Temporary CV Upload Test Button -->
              <button @click="testCvUpload" class="btn-secondary">
                Test CV Upload
              </button>
              <UserDropdown 
                :current-user="currentUser"
                @logout="handleLogout"
              />
            </div>
          </div>
        </div>
      </div>
    </header>

    <!-- Hero Section -->
    <section class="hero-section">
      <div class="content-container">
        <div class="max-w-4xl mx-auto mt-10 px-10 sm:px-6 lg:px-8 text-center">
          <h1 class="hero-title">
            Your CV optimized<br>
            for MBB, IB & PE<br>
          </h1>
          
          <button @click="createForFree" class="btn-primary-lg mt-10">
            Create for Free
          </button>
        </div>
      </div>
    </section>

    <!-- Features Section -->
    <section class="features-section">
      <div class="section-container">
        <div class="space-y-20">
          
          <!-- Row 1: Success Proven (Text Left, Image Right) -->
          <div class="feature-grid">
            <div class="feature-text">
              <h3 class="feature-title">Success proven.</h3>
              <p class="feature-description">
                Trusted by successful candidates in Consulting, Investment Banking & Private Equity.
              </p>
            </div>
            <div class="feature-image-container">
              <img :src="referenceCompaniesImage" alt="Reference Companies Logos" class="feature-image rounded-lg" />
            </div>
          </div>

          <!-- Row 2: Well-structured (Image Left, Text Right) -->
          <div class="feature-grid">
            <div class="feature-image-container-left">
              <img :src="exampleCvImage" alt="Example CV" class="feature-image rounded-lg" />
            </div>
            <div class="feature-text order-1 lg:order-2">
              <h3 class="feature-title">Well-structured.</h3>
              <p class="feature-description">
                Let your accomplishments speak for themselves, in a format expected by recruiters and hiring managers.
              </p>
            </div>
          </div>

          <!-- Row 3: Completely Free (Text Left, Image Right) -->
          <div class="feature-grid">
            <div class="feature-text">
              <h3 class="feature-title">Easy & fast.</h3>
              <p class="feature-description">
                Save your information and create new fittting CVs in seconds for each application.
              </p>
            </div>
            <div class="feature-image-container">
              <img :src="exampleProfileImage" alt="Example Profile" class="feature-image rounded-lg" />
            </div>
          </div>

        </div>
      </div>
    </section>

    <!-- CTA Section -->
    <section class="cta-section">
      <div class="content-container">
        <h2 class="section-title">
          Create your CV in minutes.
        </h2>
        <p class="section-description">
          No account required.
        </p>
        <button @click="signUpNow" class="btn-primary-lg">
          Create for Free
        </button>
      </div>
    </section>

    <!-- Footer -->
    <footer class="app-footer">
      <div class="section-container">
        <div class="footer-grid">
          <!-- Logo -->
          <div class="md:col-span-1">
            <div class="text-2xl font-bold mb-4">cv-tool.com</div>
          </div>
        </div>
      </div>
    </footer>
  </div>
</template>

<script>
import { ref, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import logoImage from './assets/icons/cv-tool.png'
import referenceCompaniesImage from './assets/images/reference-companies-logos.png'
import exampleCvImage from './assets/images/example-cv.png'
import exampleProfileImage from './assets/images/example-profile.png'
import UserDropdown from './components/UserDropdown.vue'

export default {
  name: 'LandingPage',
  components: {
    UserDropdown
  },
  setup() {
    const isDarkMode = ref(false)
    const router = useRouter()
    const isAuthenticated = ref(false)
    const currentUser = ref(null)
    let mediaQuery = null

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
          } else {
            isAuthenticated.value = false
            currentUser.value = null
          }
        } else {
          isAuthenticated.value = false
          currentUser.value = null
        }
      } catch (error) {
        console.error('Error checking auth status:', error)
        isAuthenticated.value = false
        currentUser.value = null
      }
    }

    // Handle logout
    const handleLogout = async () => {
      try {
        const response = await fetch('/api/users/signout', {
          method: 'DELETE',
          headers: {
            'Accept': 'application/json',
            'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]')?.getAttribute('content') || ''
          }
        })

        if (response.ok) {
          isAuthenticated.value = false
          currentUser.value = null
          router.push('/')
        }
      } catch (error) {
        console.error('Error during logout:', error)
      }
    }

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

      // Check authentication status on component mount
      checkAuthStatus()
    })

    // Clean up event listener
    onUnmounted(() => {
      if (mediaQuery) {
        mediaQuery.removeEventListener('change', updateDarkMode)
      }
    })

    const createForFree = () => {
      // Navigate to CV creation page using Vue Router
      router.push('/cv-creator')
    }

    const signUpNow = () => {
      // Navigate to CV creation page using Vue Router
      router.push('/cv-creator')
    }

    const goToLogin = () => {
      router.push('/login')
    }

    const goToProfile = () => {
      router.push('/profile')
    }


    return {
      isDarkMode,
      isAuthenticated,
      currentUser,
      createForFree,
      signUpNow,
      goToLogin,
      goToProfile,
      handleLogout,
      logoImage,
      referenceCompaniesImage,
      exampleCvImage,
      exampleProfileImage
    }
  }
}
</script>