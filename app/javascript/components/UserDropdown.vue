<template>
  <div class="user-dropdown-container" ref="dropdownContainer">
    <!-- User Icon Button -->
    <button 
      @click="toggleDropdown" 
      class="user-dropdown-trigger"
      :class="{ 'active': isOpen }"
      type="button"
    >
      <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"></path>
      </svg>
      <!-- Chevron down icon -->
      <svg class="w-4 h-4 ml-1 transition-transform duration-200" :class="{ 'rotate-180': isOpen }" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
      </svg>
    </button>

    <!-- Dropdown Menu -->
    <div 
      v-if="isOpen" 
      class="user-dropdown-menu"
      @click.stop
    >
      <div class="dropdown-header" v-if="currentUser">
        <div class="user-name">{{ currentUser.full_name }}</div>
        <div class="user-email">{{ currentUser.email }}</div>
      </div>
      
      <div class="dropdown-divider"></div>
      
      <a 
        href="/profile" 
        class="dropdown-item"
        @click="closeDropdown"
      >
        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"></path>
        </svg>
        Profile
      </a>
      
      <button 
        @click="handleLogout" 
        class="dropdown-item logout-item"
        type="button"
      >
        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"></path>
        </svg>
        Logout
      </button>
    </div>
  </div>
</template>

<script>
import { ref, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'

export default {
  name: 'UserDropdown',
  props: {
    currentUser: {
      type: Object,
      required: true
    }
  },
  emits: ['logout'],
  setup(props, { emit }) {
    const router = useRouter()
    const isOpen = ref(false)
    const dropdownContainer = ref(null)

    const toggleDropdown = () => {
      isOpen.value = !isOpen.value
    }

    const closeDropdown = () => {
      isOpen.value = false
    }

    const handleLogout = async () => {
      closeDropdown()
      emit('logout')
    }

    // Close dropdown when clicking outside
    const handleClickOutside = (event) => {
      if (dropdownContainer.value && !dropdownContainer.value.contains(event.target)) {
        closeDropdown()
      }
    }

    // Close dropdown on escape key
    const handleKeyDown = (event) => {
      if (event.key === 'Escape') {
        closeDropdown()
      }
    }

    onMounted(() => {
      document.addEventListener('click', handleClickOutside)
      document.addEventListener('keydown', handleKeyDown)
    })

    onUnmounted(() => {
      document.removeEventListener('click', handleClickOutside)
      document.removeEventListener('keydown', handleKeyDown)
    })

    return {
      isOpen,
      dropdownContainer,
      toggleDropdown,
      closeDropdown,
      handleLogout
    }
  }
}
</script>

<style scoped>
.user-dropdown-container {
  position: relative;
  display: inline-block;
}

.user-dropdown-trigger {
  @apply flex items-center px-3 py-2 text-sm text-gray-600 dark:text-gray-300 hover:text-gray-900 dark:hover:text-white border border-gray-300 dark:border-gray-600 rounded-md hover:bg-gray-50 dark:hover:bg-gray-700 transition-colors duration-200;
}

.user-dropdown-trigger.active {
  @apply bg-gray-50 dark:bg-gray-700 text-gray-900 dark:text-white;
}

.user-dropdown-menu {
  position: absolute;
  top: 100%;
  right: 0;
  z-index: 50;
  min-width: 200px;
  margin-top: 0.5rem;
  @apply bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-md shadow-lg py-1;
  animation: dropdownSlideIn 0.15s ease-out;
}

@keyframes dropdownSlideIn {
  from {
    opacity: 0;
    transform: translateY(-5px) scale(0.95);
  }
  to {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

.dropdown-header {
  @apply px-4 py-3;
}

.user-name {
  @apply text-sm font-medium text-gray-900 dark:text-white truncate;
}

.user-email {
  @apply text-xs text-gray-500 dark:text-gray-400 truncate;
}

.dropdown-divider {
  @apply border-t border-gray-200 dark:border-gray-700 my-1;
}

.dropdown-item {
  @apply flex items-center space-x-2 w-full px-4 py-2 text-sm text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700 hover:text-gray-900 dark:hover:text-white transition-colors duration-150 text-left;
  border: none;
  background: none;
  cursor: pointer;
  text-decoration: none;
}

.dropdown-item svg {
  @apply flex-shrink-0;
}

.logout-item {
  @apply text-red-600 dark:text-red-400 hover:bg-red-50 dark:hover:bg-red-900/20 hover:text-red-700 dark:hover:text-red-300;
}
</style>