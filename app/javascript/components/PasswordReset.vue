<template>
  <div class="min-h-screen bg-gray-50 dark:bg-gray-900 flex flex-col justify-center py-12 sm:px-6 lg:px-8">
    <div class="sm:mx-auto sm:w-full sm:max-w-md">
      <!-- cv-tool.com Logo -->
      <div class="flex justify-center mb-6">
        <img 
          :src="logoUrl" 
          alt="cv-tool.com" 
          class="h-16 w-auto"
        />
      </div>
      
      <h2 class="text-center text-3xl font-extrabold text-gray-900 dark:text-white">
        Reset Your Password
      </h2>
      <p class="mt-2 text-center text-sm text-gray-600 dark:text-gray-400">
        Enter your new password below
      </p>
    </div>

    <div class="mt-8 sm:mx-auto sm:w-full sm:max-w-md">
      <div class="bg-white dark:bg-gray-800 py-8 px-4 shadow sm:rounded-lg sm:px-10">
        <!-- Success state -->
        <div v-if="success" class="text-center">
          <div class="mx-auto flex items-center justify-center h-12 w-12 rounded-full bg-green-100 dark:bg-green-900">
            <svg class="h-6 w-6 text-green-600 dark:text-green-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7" />
            </svg>
          </div>
          <h3 class="mt-4 text-lg font-medium text-gray-900 dark:text-white">
            Password Reset Successfully!
          </h3>
          <p class="mt-2 text-sm text-gray-600 dark:text-gray-400">
            Your password has been changed. You can now sign in with your new password.
          </p>
          <div class="mt-6">
            <router-link
              to="/login"
              class="w-full flex justify-center py-2 px-4 border border-transparent rounded-md shadow-sm text-sm font-medium text-white bg-orange-600 hover:bg-orange-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-orange-500"
            >
              Sign In
            </router-link>
          </div>
        </div>

        <!-- Password reset form -->
        <form v-else class="space-y-6" @submit.prevent="handleSubmit">
          <!-- Error message -->
          <div v-if="error" class="rounded-md bg-red-50 dark:bg-red-900 p-4">
            <div class="flex">
              <div class="flex-shrink-0">
                <svg class="h-5 w-5 text-red-400" viewBox="0 0 20 20" fill="currentColor">
                  <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd" />
                </svg>
              </div>
              <div class="ml-3">
                <h3 class="text-sm font-medium text-red-800 dark:text-red-200">
                  {{ error }}
                </h3>
              </div>
            </div>
          </div>

          <div>
            <label for="password" class="block text-sm font-medium text-gray-700 dark:text-gray-300">
              New Password
            </label>
            <div class="mt-1">
              <input 
                id="password" 
                v-model="password" 
                name="password" 
                type="password" 
                autocomplete="new-password" 
                required 
                class="appearance-none block w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-md shadow-sm placeholder-gray-400 focus:outline-none focus:ring-orange-500 focus:border-orange-500 sm:text-sm dark:bg-gray-700 dark:text-white"
                placeholder="Enter your new password"
              >
            </div>
          </div>

          <div>
            <label for="password_confirmation" class="block text-sm font-medium text-gray-700 dark:text-gray-300">
              Confirm New Password
            </label>
            <div class="mt-1">
              <input 
                id="password_confirmation" 
                v-model="passwordConfirmation" 
                name="password_confirmation" 
                type="password" 
                autocomplete="new-password" 
                required 
                class="appearance-none block w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-md shadow-sm placeholder-gray-400 focus:outline-none focus:ring-orange-500 focus:border-orange-500 sm:text-sm dark:bg-gray-700 dark:text-white"
                placeholder="Confirm your new password"
              >
            </div>
          </div>

          <!-- Password requirements -->
          <div class="text-sm text-gray-600 dark:text-gray-400">
            <p class="font-medium">Password requirements:</p>
            <ul class="mt-1 list-disc list-inside space-y-1">
              <li>At least 6 characters long</li>
              <li>Both passwords must match</li>
            </ul>
          </div>

          <div>
            <button 
              type="submit" 
              :disabled="isLoading || !isPasswordValid"
              class="w-full flex justify-center py-2 px-4 border border-transparent rounded-md shadow-sm text-sm font-medium text-white bg-orange-600 hover:bg-orange-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-orange-500 disabled:opacity-50"
            >
              <svg 
                v-if="isLoading" 
                class="animate-spin -ml-1 mr-3 h-5 w-5 text-white" 
                xmlns="http://www.w3.org/2000/svg" 
                fill="none" 
                viewBox="0 0 24 24"
              >
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              {{ isLoading ? 'Updating Password...' : 'Update Password' }}
            </button>
          </div>

          <div class="text-center">
            <router-link to="/login" class="text-sm text-orange-600 hover:text-orange-500">
              Back to Sign In
            </router-link>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, computed, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import logoUrl from '../assets/icons/cv-tool.png'

export default {
  name: 'PasswordReset',
  
  setup() {
    const router = useRouter()
    const route = useRoute()
    
    const password = ref('')
    const passwordConfirmation = ref('')
    const isLoading = ref(false)
    const error = ref('')
    const success = ref(false)
    const resetToken = ref('')

    const getCSRFToken = () => {
      const meta = document.querySelector('meta[name="csrf-token"]')
      return meta ? meta.getAttribute('content') : null
    }

    const isPasswordValid = computed(() => {
      return password.value.length >= 6 && 
             password.value === passwordConfirmation.value
    })

    const handleSubmit = async () => {
      if (!isPasswordValid.value) {
        error.value = 'Please ensure both passwords match and are at least 6 characters long.'
        return
      }

      if (!resetToken.value) {
        error.value = 'Invalid reset token. Please use the link from your email.'
        return
      }

      try {
        isLoading.value = true
        error.value = ''

        const response = await fetch('/users/password', {
          method: 'PUT',
          headers: {
            'Content-Type': 'application/json',
            'X-CSRF-Token': getCSRFToken(),
          },
          body: JSON.stringify({
            user: {
              password: password.value,
              password_confirmation: passwordConfirmation.value,
              reset_password_token: resetToken.value
            }
          })
        })

        const data = await response.json()

        if (data.success) {
          success.value = true
        } else {
          error.value = data.message || 'Failed to reset password'
          if (data.errors && data.errors.length > 0) {
            error.value = data.errors.join(', ')
          }
        }
      } catch (err) {
        console.error('Password reset error:', err)
        error.value = 'Failed to reset password. Please try again.'
      } finally {
        isLoading.value = false
      }
    }

    onMounted(() => {
      // Get the reset token from URL parameters
      resetToken.value = route.query.reset_password_token || ''
      
      if (!resetToken.value) {
        error.value = 'Invalid password reset link. Please use the link from your email.'
      }
    })

    return {
      password,
      passwordConfirmation,
      isLoading,
      error,
      success,
      isPasswordValid,
      handleSubmit,
      logoUrl
    }
  }
}
</script>