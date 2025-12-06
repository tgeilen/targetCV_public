<template>
  <div v-if="isOpen" class="modal-overlay" @click="closeModal">
    <div class="download-modal" @click.stop>
      <!-- Upper section: Sign up encouragement or success message -->
      <div class="signup-section">
        <!-- Success state - show after successful registration -->
        <EmailConfirmationSuccess 
          v-if="registrationSuccess"
          :email="registeredEmail"
          @close="closeModal"
          @go-to-login="goToLogin"
        />

        <!-- Registration form - show initially -->
        <div v-else class="signup-header">
          <img src="../assets/icons/cv-tool.png" alt="cv-tool.com Logo" class="logo-image" />
          <button @click="closeModal" class="modal-close-btn">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
            </svg>
          </button>
          <h2 class="signup-title">Save for next time?</h2>
          <p class="signup-subtitle">
            Tired of typing all your information every time? Create an account to save your CV and update it anywhere, anytime, for free.
          </p>
        </div>
      

      <!-- Error Alert -->
      <div v-if="error && !registrationSuccess" class="bg-red-50 dark:bg-red-900 p-4 rounded-md mb-4 mx-8">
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

      <!-- Registration form -->
      <div v-if="!registrationSuccess">
        <form @submit.prevent="handleSignup" class="signup-form">
          <div class="form-row">
            <div class="form-group">
              <label for="signup-first-name" class="form-label">First Name</label>
              <input
                id="signup-first-name"
                v-model="signupForm.first_name"
                type="text"
                required
                class="form-input"
                placeholder="First name"
              />
            </div>
            <div class="form-group">
              <label for="signup-last-name" class="form-label">Last Name</label>
              <input
                id="signup-last-name"
                v-model="signupForm.last_name"
                type="text"
                required
                class="form-input"
                placeholder="Last name"
              />
            </div>
          </div>
          
          <div class="form-group">
            <label for="signup-email" class="form-label">Email</label>
            <input
              id="signup-email"
              v-model="signupForm.email"
              type="email"
              required
              class="form-input"
              placeholder="Enter your email"
            />
          </div>
          
          <div class="form-group">
            <label for="signup-password" class="form-label">Password</label>
            <input
              id="signup-password"
              v-model="signupForm.password"
              type="password"
              required
              class="form-input"
              placeholder="Create a password"
              minlength="6"
            />
          </div>

          <button
            type="submit"
            :disabled="isSigningUp"
            class="signup-btn"
          >
            <span v-if="isSigningUp">
              <svg class="inline w-4 h-4 mr-2 animate-spin" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              Creating account...
            </span>
            <span v-else>
              Create Account & Download
            </span>
          </button>
        </form>

        <div class="benefits-list">
          <div class="benefit-item">
            <svg class="benefit-icon" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
            </svg>
            <span>Save multiple CV versions</span>
          </div>
          <div class="benefit-item">
            <svg class="benefit-icon" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
            </svg>
            <span>Access from any device</span>
          </div>
          <div class="benefit-item">
            <svg class="benefit-icon" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
            </svg>
            <span>Never lose your progress</span>
          </div>
        </div>

        <!-- Dividing line -->
        <div class="divider">
          <div class="divider-line"></div>
          <span class="divider-text">or</span>
          <div class="divider-line"></div>
        </div>
      </div>
        <!-- Lower section: Guest download -->
        <div class="guest-section">
          <p 
            @click="handleGuestDownload"
            :class="{ 'downloading': isDownloading }"
            class="guest-text clickable"
          >
            <span v-if="isDownloading">
              <svg class="inline w-4 h-4 mr-2 animate-spin" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              Generating PDF...
            </span>
            <span v-else>
              Just need the PDF? Click here to download it without creating an account.
            </span>
          </p>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { ref } from 'vue'
import EmailConfirmationSuccess from './EmailConfirmationSuccess.vue'
import './shared-modal.css'

export default {
  name: 'DownloadModal',
  components: {
    EmailConfirmationSuccess
  },
  props: {
    isOpen: {
      type: Boolean,
      default: false
    },
    cvData: {
      type: Object,
      default: null
    }
  },
  emits: ['close', 'download', 'signup-success'],
  setup(props, { emit }) {
    const isSigningUp = ref(false)
    const isDownloading = ref(false)
    const error = ref('')
    const registrationSuccess = ref(false)
    const registeredEmail = ref('')
    
    const signupForm = ref({
      first_name: '',
      last_name: '',
      email: '',
      password: ''
    })

    const closeModal = () => {
      // Reset state when closing
      registrationSuccess.value = false
      registeredEmail.value = ''
      error.value = ''
      // Reset form
      signupForm.value = {
        first_name: '',
        last_name: '',
        email: '',
        password: ''
      }
      emit('close')
    }

    const handleSignup = async () => {
      try {
        isSigningUp.value = true
        error.value = ''
        
        const requestBody = {
          user: {
            first_name: signupForm.value.first_name,
            last_name: signupForm.value.last_name,
            email: signupForm.value.email,
            password: signupForm.value.password,
            password_confirmation: signupForm.value.password
          }
        }

        // Include CV data if it exists
        if (props.cvData) {
          requestBody.cv_data = props.cvData
        }
        
        const response = await fetch('/api/users', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'X-CSRF-Token': getCSRFToken(),
            'Accept': 'application/json'
          },
          body: JSON.stringify(requestBody)
        })

        const data = await response.json()
        
        if (data.success) {
          // Trigger download first
          emit('download')
          
          // Then emit signup success and close modal
          emit('signup-success', data)
          
          // Small delay to ensure download starts before redirect
          setTimeout(() => {
            closeModal()
            // Redirect to dashboard where we'll check confirmation status
            window.location.href = '/dashboard'
          }, 500)
        } else {
          error.value = data.message || (data.errors && data.errors.join(', ')) || 'Registration failed'
        }
      } catch (error) {
        console.error('Signup error:', error)
        error.value = 'An error occurred. Please try again.'
      } finally {
        isSigningUp.value = false
      }
    }

    const goToLogin = () => {
      closeModal()
      // Navigate to login page
      window.location.href = '/login'
    }

    const handleGuestDownload = async () => {
      try {
        isDownloading.value = true
        
        // Call the backend download endpoint with CV data for tracking
        const response = await fetch('/cv/download', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'X-CSRF-Token': getCSRFToken(),
            'Accept': 'application/json'
          },
          body: JSON.stringify({
            cv_data: props.cvData
          })
        })

        const data = await response.json()
        
        if (data.success) {
          // The backend just tracks the download, now trigger frontend PDF generation
          if (data.use_frontend_generation) {
            // Emit download event to trigger frontend PDF generation
            emit('download')
          }
        } else {
          console.error('Download failed:', data.message)
          error.value = data.message || 'Download failed. Please try again.'
        }
      } catch (err) {
        console.error('Download error:', err)
        error.value = 'An error occurred during download. Please try again.'
      } finally {
        // Reset downloading state after a short delay
        setTimeout(() => {
          isDownloading.value = false
          if (!error.value) {
            closeModal()
          }
        }, 1000)
      }
    }

    const getCSRFToken = () => {
      const meta = document.querySelector('meta[name="csrf-token"]')
      return meta ? meta.getAttribute('content') : null
    }

    return {
      signupForm,
      isSigningUp,
      isDownloading,
      error,
      registrationSuccess,
      registeredEmail,
      closeModal,
      handleSignup,
      handleGuestDownload,
      goToLogin
    }
  }
}
</script>

<style scoped>
/* Component-specific styles for DownloadModal */
.download-modal {
  background: white;
  border-radius: 12px;
  max-width: 480px;
  width: 100%;
  max-height: 90vh;
  overflow-y: auto;
  position: relative;
  box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);
}

.form-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 1rem;
}

.logo-image {
  width: auto;
  height: 40px;
  margin: 0 auto 1.5rem;
  display: block;
}

.signup-section {
  padding-bottom: 1.5rem;
}

.divider {
  display: flex;
  align-items: center;
  padding: 0 2rem;
}

.divider-line {
  flex: 1;
  height: 1px;
  background: #e5e7eb;
}

.divider-text {
  padding: 0 1rem;
  color: #9ca3af;
  font-size: 0.875rem;
  font-weight: 500;
}

.guest-section {
  padding: 1.5rem 2rem 2rem;
  text-align: center;
}

.guest-text {
  color: #6b7280;
  margin-bottom: 1rem;
  font-size: 0.9rem;
}

.guest-text.clickable {
  cursor: pointer;
  transition: all 0.2s ease;
  text-decoration: underline;
  text-decoration-color: transparent;
}

.guest-text.clickable:hover {
  color: #374151;
  text-decoration-color: #6b7280;
}

.guest-text.downloading {
  cursor: not-allowed;
  opacity: 0.6;
}

/* Dark mode support for component-specific styles */
.dark .download-modal {
  background: #1f2937;
}

.dark .divider-line {
  background: #4b5563;
}

.dark .divider-text {
  color: #6b7280;
}

.dark .guest-text {
  color: #9ca3af;
}

.dark .guest-text.clickable:hover {
  color: #d1d5db;
  text-decoration-color: #9ca3af;
}
</style>