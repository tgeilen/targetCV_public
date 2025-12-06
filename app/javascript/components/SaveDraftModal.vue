<template>
  <div v-if="isOpen" class="modal-overlay" @click="closeModal">
    <div class="save-draft-modal" @click.stop>
      <!-- Signup section for saving drafts -->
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
          <h2 class="signup-title">Save your progress!</h2>
          <p class="signup-subtitle">
            Create an account to save your CV draft and never lose your work. Access it from anywhere and continue editing whenever you want.
          </p>
        </div>

        <!-- Error Alert -->
        <div v-if="error && !registrationSuccess" class="bg-red-50 dark:bg-red-900 p-4 rounded-md mb-4">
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
                <label for="save-draft-first-name" class="form-label">First Name</label>
                <input
                  id="save-draft-first-name"
                  v-model="signupForm.first_name"
                  type="text"
                  required
                  class="form-input"
                  placeholder="First name"
                />
              </div>
              <div class="form-group">
                <label for="save-draft-last-name" class="form-label">Last Name</label>
                <input
                  id="save-draft-last-name"
                  v-model="signupForm.last_name"
                  type="text"
                  required
                  class="form-input"
                  placeholder="Last name"
                />
              </div>
            </div>
            
            <div class="form-group">
              <label for="save-draft-email" class="form-label">Email</label>
              <input
                id="save-draft-email"
                v-model="signupForm.email"
                type="email"
                required
                class="form-input"
                placeholder="Enter your email"
              />
            </div>
            
            <div class="form-group">
              <label for="save-draft-password" class="form-label">Password</label>
              <input
                id="save-draft-password"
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
                Create Account & Save Draft
              </span>
            </button>
          </form>

          <div class="benefits-list">
            <div class="benefit-item">
              <svg class="benefit-icon" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
              </svg>
              <span>Auto-save your progress</span>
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
              <span>Create multiple CV versions</span>
            </div>
            <div class="benefit-item">
              <svg class="benefit-icon" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
              </svg>
              <span>Never lose your work again</span>
            </div>
          </div>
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
  name: 'SaveDraftModal',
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
  emits: ['close', 'save-draft', 'signup-success'],
  setup(props, { emit }) {
    const isSigningUp = ref(false)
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
          // Redirect to dashboard immediately after successful signup
          emit('signup-success', data)
          closeModal()
          
          // Redirect to dashboard where we'll check confirmation status
          window.location.href = '/dashboard'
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

    const getCSRFToken = () => {
      const meta = document.querySelector('meta[name="csrf-token"]')
      return meta ? meta.getAttribute('content') : null
    }

    return {
      signupForm,
      isSigningUp,
      error,
      registrationSuccess,
      registeredEmail,
      closeModal,
      handleSignup,
      goToLogin
    }
  }
}
</script>

<style scoped>
/* Component-specific styles for SaveDraftModal */
.save-draft-modal {
  background: white;
  border-radius: 12px;
  max-width: 480px;
  width: 100%;
  max-height: 90vh;
  overflow-y: auto;
  position: relative;
  box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);
}

.logo-image {
  width: auto;
  height: 40px;
  margin: 0 auto 1.5rem;
  display: block;
}

.signup-section {
  padding: 2rem;
}

.form-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 1rem;
}

/* Dark mode support for component-specific styles */
.dark .save-draft-modal {
  background: #1f2937;
}
</style>