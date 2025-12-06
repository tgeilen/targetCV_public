<template>
  <div class="min-h-screen bg-gray-50 dark:bg-gray-900 flex flex-col justify-center py-12 sm:px-6 lg:px-8">
    <div class="sm:mx-auto sm:w-full sm:max-w-md">
      <!-- cv-tool.com Logo -->
      <div class="logo-container">
        <img 
          src="../assets/icons/cv-tool.png" 
          alt="cv-tool.com" 
          class="logo"
        />
      </div>
      
      <h2 class="text-center text-3xl font-extrabold text-gray-900 dark:text-white">
        Email Confirmed!
      </h2>
      
      
    </div>

    <div class="mt-8 sm:mx-auto sm:w-full sm:max-w-md">
      <div class="bg-white dark:bg-gray-800 py-8 px-4 shadow sm:rounded-lg sm:px-10">
        
        <!-- Loading state -->
        <div v-if="status === 'loading'" class="text-center">
          <svg class="animate-spin h-12 w-12 mx-auto text-orange-600" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
            <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
            <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
          </svg>
          <p class="mt-4 text-sm text-gray-600 dark:text-gray-400">
            Confirming your email address...
          </p>
        </div>

        <!-- Success state -->
        <div v-else-if="status === 'success'" class="text-center">
          <div class="mx-auto flex items-center justify-center h-12 w-12 rounded-full bg-green-100 dark:bg-green-900">
            <svg class="h-6 w-6 text-green-600 dark:text-green-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7" />
            </svg>
          </div>
          <h3 class="mt-4 text-lg font-medium text-gray-900 dark:text-white">
            Email Confirmed!
          </h3>
          <p class="mt-2 text-sm text-gray-600 dark:text-gray-400">
            Welcome to cv-tool.com! Redirecting you to your dashboard...
          </p>
          <div class="mt-4">
            <div class="w-full bg-gray-200 rounded-full h-2.5 dark:bg-gray-700">
              <div class="bg-orange-600 h-2.5 rounded-full animate-pulse" :style="{ width: progressWidth + '%' }"></div>
            </div>
          </div>
        </div>

        <!-- Error state -->
        <div v-else-if="status === 'error'" class="text-center">
          <div class="mx-auto flex items-center justify-center h-12 w-12 rounded-full bg-red-100 dark:bg-red-900">
            <svg class="h-6 w-6 text-red-600 dark:text-red-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
            </svg>
          </div>
          <h3 class="mt-4 text-lg font-medium text-gray-900 dark:text-white">
            Confirmation Failed
          </h3>
          <p class="mt-2 text-sm text-gray-600 dark:text-gray-400">
            {{ errorMessage }}
          </p>
          <div class="mt-6 space-y-3">
            <a
              href="/login"
              class="w-full flex justify-center py-2 px-4 border border-transparent rounded-md shadow-sm text-sm font-medium text-white bg-orange-600 hover:bg-orange-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-orange-500"
            >
              Go to Sign In
            </a>
          </div>
        </div>

      </div>
    </div>
  </div>
</template>

<script>
import { ref, onMounted } from 'vue'

export default {
  name: 'SimpleEmailConfirmation',
  
  setup() {
    const status = ref('loading') // 'loading', 'success', 'error'
    const errorMessage = ref('')
    const progressWidth = ref(0)

    const getCSRFToken = () => {
      const meta = document.querySelector('meta[name="csrf-token"]')
      return meta ? meta.getAttribute('content') : null
    }

    const getUrlParams = () => {
      const urlParams = new URLSearchParams(window.location.search)
      return urlParams.get('confirmation_token')
    }

    const confirmEmail = async () => {
      const token = getUrlParams()
      
      if (!token) {
        status.value = 'error'
        errorMessage.value = 'Invalid confirmation link. The confirmation token is missing.'
        return
      }

      try {
        const response = await fetch(`/api/users/confirmations?confirmation_token=${encodeURIComponent(token)}`, {
          method: 'GET',
          headers: {
            'Content-Type': 'application/json',
            'X-CSRF-Token': getCSRFToken(),
          }
        })

        const data = await response.json()

        if (data.success) {
          status.value = 'success'
          
          // Show progress bar animation
          let progress = 0
          const progressInterval = setInterval(() => {
            progress += 10
            progressWidth.value = progress
            if (progress >= 100) {
              clearInterval(progressInterval)
            }
          }, 200)
          
          // Redirect after 2 seconds
          setTimeout(() => {
            window.location.href = '/dashboard'
          }, 2000)
        } else {
          status.value = 'error'
          errorMessage.value = data.message || 'Invalid or expired confirmation token'
        }
      } catch (err) {
        console.error('Confirmation error:', err)
        status.value = 'error'
        errorMessage.value = 'Failed to confirm email. Please try again.'
      }
    }

    onMounted(() => {
      confirmEmail()
    })

    return {
      status,
      errorMessage,
      progressWidth
    }
  }
}
</script>

<style scoped>
.animate-pulse {
  animation: pulse 2s cubic-bezier(0.4, 0, 0.6, 1) infinite;
}

@keyframes pulse {
  0%, 100% {
    opacity: 1;
  }
  50% {
    opacity: .5;
  }
}

.logo-container {
  display: flex;
  justify-content: center;
  margin-bottom: 1.5rem;
}

.logo {
  height: 4rem;
  width: auto;
}

.bg-green-50 {
  background-color: #f0fff4;
}

.bg-green-100 {
  background-color: #dcfce7;
}

.bg-green-900 {
  background-color: #065f46;
}

.text-green-400 {
  color: #4ade80;
}

.text-green-600 {
  color: #16a34a;
}

.text-green-800 {
  color: #065f46;
}
</style>