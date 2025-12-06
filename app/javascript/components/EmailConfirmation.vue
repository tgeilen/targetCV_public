<template>
  <div class="min-h-screen bg-gray-50 dark:bg-gray-900 flex flex-col justify-center py-12 sm:px-6 lg:px-8">
    <div class="sm:mx-auto sm:w-full sm:max-w-md">
      <!-- cv-tool.com Logo -->
      <div class="flex justify-center mb-6">
        <img 
          :src="logoUrl" 
          alt="cv-tool.com" 
          class="h-16 w-auto"
        >
      </div>
      
      <h2 class="text-center text-3xl font-extrabold text-gray-900 dark:text-white">
        Email Confirmation
      </h2>
    </div>

    <div class="mt-8 sm:mx-auto sm:w-full sm:max-w-md">
      <div class="bg-white dark:bg-gray-800 py-8 px-4 shadow sm:rounded-lg sm:px-10">
        <!-- Loading state -->
        <div v-if="isLoading" class="text-center">
          <svg class="animate-spin h-12 w-12 mx-auto text-orange-600" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
            <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
            <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
          </svg>
          <p class="mt-4 text-sm text-gray-600 dark:text-gray-400">
            Confirming your email address...
          </p>
        </div>

        <!-- Success state -->
        <div v-else-if="confirmed" class="text-center">
          <div class="mx-auto flex items-center justify-center h-12 w-12 rounded-full bg-green-100 dark:bg-green-900">
            <svg class="h-6 w-6 text-green-600 dark:text-green-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7" />
            </svg>
          </div>
          <h3 class="mt-4 text-lg font-medium text-gray-900 dark:text-white">
            Email Confirmed!
          </h3>
          <p class="mt-2 text-sm text-gray-600 dark:text-gray-400">
            Welcome to cv-tool.com! Your account has been successfully confirmed.
          </p>
          <div class="mt-6">
            <button
              @click="goToDashboard"
              class="w-full flex justify-center py-2 px-4 border border-transparent rounded-md shadow-sm text-sm font-medium text-white bg-orange-600 hover:bg-orange-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-orange-500"
            >
              Go to Dashboard
            </button>
          </div>
        </div>

        <!-- Error state -->
        <div v-else-if="error" class="text-center">
          <div class="mx-auto flex items-center justify-center h-12 w-12 rounded-full bg-red-100 dark:bg-red-900">
            <svg class="h-6 w-6 text-red-600 dark:text-red-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
            </svg>
          </div>
          <h3 class="mt-4 text-lg font-medium text-gray-900 dark:text-white">
            Confirmation Failed
          </h3>
          <p class="mt-2 text-sm text-gray-600 dark:text-gray-400">
            {{ error }}
          </p>
          <div class="mt-6 space-y-3">
            <button
              @click="resendConfirmation"
              :disabled="isResending"
              class="w-full flex justify-center py-2 px-4 border border-transparent rounded-md shadow-sm text-sm font-medium text-white bg-orange-600 hover:bg-orange-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-orange-500 disabled:opacity-50"
            >
              <svg 
                v-if="isResending" 
                class="animate-spin -ml-1 mr-3 h-5 w-5 text-white" 
                xmlns="http://www.w3.org/2000/svg" 
                fill="none" 
                viewBox="0 0 24 24"
              >
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              {{ isResending ? 'Sending...' : 'Resend Confirmation Email' }}
            </button>
            <router-link
              to="/login"
              class="w-full flex justify-center py-2 px-4 border border-gray-300 dark:border-gray-600 rounded-md shadow-sm text-sm font-medium text-gray-700 dark:text-gray-300 bg-white dark:bg-gray-700 hover:bg-gray-50 dark:hover:bg-gray-600 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-orange-500"
            >
              Back to Sign In
            </router-link>
          </div>
        </div>

        <!-- Resend success message -->
        <div v-if="resendSuccess" class="mt-4 rounded-md bg-green-50 dark:bg-green-900 p-4">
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
      </div>
    </div>
  </div>
</template>

<script>
import { ref, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import logoUrl from '../assets/icons/cv-tool.png'

export default {
  name: 'EmailConfirmation',
  
  setup() {
    const router = useRouter()
    const route = useRoute()
    
    const isLoading = ref(false)
    const confirmed = ref(false)
    const error = ref('')
    const isResending = ref(false)
    const resendSuccess = ref(false)
    const userEmail = ref('')

    const getCSRFToken = () => {
      const meta = document.querySelector('meta[name="csrf-token"]')
      return meta ? meta.getAttribute('content') : null
    }

    const confirmEmail = async () => {
      const token = route.query.confirmation_token
      
      if (!token) {
        error.value = 'Invalid confirmation link. The confirmation token is missing.'
        return
      }

      try {
        isLoading.value = true
        
        const response = await fetch(`/users/confirmation?confirmation_token=${encodeURIComponent(token)}`, {
          method: 'GET',
          headers: {
            'Content-Type': 'application/json',
            'X-CSRF-Token': getCSRFToken(),
          }
        })

        const data = await response.json()

        if (data.success) {
          confirmed.value = true
          userEmail.value = data.user?.email || ''
          // User is automatically signed in after confirmation
          
          // Show brief success message then redirect to dashboard
          setTimeout(async () => {
            try {
              // Use Vue Router for consistent navigation
              await router.push('/dashboard')
            } catch (navigationError) {
              // Fallback to window.location if router navigation fails
              console.warn('Router navigation failed, using window.location:', navigationError)
              window.location.href = '/dashboard'
            }
          }, 2000) // Redirect after 2 seconds to show success message
        } else {
          error.value = data.message || 'Invalid or expired confirmation token'
        }
      } catch (err) {
        console.error('Confirmation error:', err)
        error.value = 'Failed to confirm email. Please try again.'
      } finally {
        isLoading.value = false
      }
    }

    const resendConfirmation = async () => {
      if (!userEmail.value) {
        // If we don't have the email, ask for it
        const email = prompt('Please enter your email address to resend the confirmation:')
        if (!email) return
        userEmail.value = email
      }

      try {
        isResending.value = true
        resendSuccess.value = false
        
        const response = await fetch('/users/confirmation', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'X-CSRF-Token': getCSRFToken(),
          },
          body: JSON.stringify({
            user: {
              email: userEmail.value
            }
          })
        })

        const data = await response.json()

        if (data.success) {
          resendSuccess.value = true
          error.value = '' // Clear any previous error
        } else {
          error.value = data.message || 'Failed to resend confirmation email'
        }
      } catch (err) {
        console.error('Resend confirmation error:', err)
        error.value = 'Failed to resend confirmation email. Please try again.'
      } finally {
        isResending.value = false
      }
    }

    const goToDashboard = () => {
      router.push('/dashboard')
    }

    onMounted(() => {
      // Auto-confirm if we have a token in the URL
      if (route.query.confirmation_token) {
        confirmEmail()
      } else {
        error.value = 'Invalid confirmation link. Please use the link from your email.'
      }
    })

    return {
      isLoading,
      confirmed,
      error,
      isResending,
      resendSuccess,
      confirmEmail,
      resendConfirmation,
      goToDashboard,
      logoUrl
    }
  }
}
</script>