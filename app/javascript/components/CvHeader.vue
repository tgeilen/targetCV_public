<template>
  <header class="app-header sticky top-0 z-50 shadow-sm bg-white dark:bg-gray-800">
    <div class="section-container-header">
      <div class="flex justify-between items-center h-16">
        <div class="flex items-center">
          <a :href="isAuthenticated ? '/dashboard' : '/'" class="logo-link items-center hidden sm:flex">
            <img src="../assets/icons/cv-tool.png" alt="cv-tool.com Logo" class="h-8 w-auto" />
          </a>
        </div>
        <div class="flex items-center space-x-4">
          <!-- CV Creator specific buttons - show for all users -->
          <slot name="actions"></slot>
          
          <!-- Authentication-aware header content -->
          <div v-if="!isAuthenticated" class="flex items-center space-x-2">
            <a href="/login" class="flex items-center text-sm text-gray-600 dark:text-gray-300 hover:text-orange-600 dark:hover:text-orange-400">
              <!-- Mobile: Show only icon -->
              <svg class="w-5 h-5 sm:hidden" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 16l-4-4m0 0l4-4m-4 4h14m-5 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h7a3 3 0 013 3v1"></path>
              </svg>
              <!-- Desktop: Show text -->
              <span class="hidden sm:inline">Log in</span>
            </a>
          </div>
          <div v-else class="flex items-center space-x-2">
            <!-- User dropdown for authenticated users -->
            <UserDropdown 
              :current-user="currentUser"
              @logout="$emit('logout')"
            />
          </div>
        </div>
      </div>
    </div>
  </header>
</template>

<script>
import UserDropdown from './UserDropdown.vue'

export default {
  name: 'CvHeader',
  components: {
    UserDropdown
  },
  props: {
    isAuthenticated: {
      type: Boolean,
      default: false
    },
    currentUser: {
      type: Object,
      default: null
    }
  },
  emits: ['logout']
}
</script>