<template>
  <div class="add-button-container">
    <button 
      type="button" 
      @click="handleButtonClick" 
      class="btn-add"
      ref="addButton"
    >
      <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"></path>
      </svg>
    </button>
    
    <!-- Context Menu - Only for authenticated users -->
    <div 
      v-if="showContextMenu && isAuthenticated" 
      class="context-menu"
      ref="contextMenu"
      @click.stop
    >
      <button 
        type="button" 
        @click="handleAddNew" 
        class="context-menu-item"
      >
        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"></path>
        </svg>
        {{ addNewLabel }}
      </button>
      
      <button 
        type="button" 
        @click="handleAddFromMaster" 
        class="context-menu-item"
      >
        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 7v10c0 2.21 3.582 4 8 4s8-1.79 8-4V7M4 7c0 2.21 3.582 4 8 4s8-1.79 8-4M4 7c0-2.21 3.582-4 8-4s8 1.79 8 4"></path>
        </svg>
        {{ addFromMasterLabel }}
      </button>
    </div>
  </div>
</template>

<script>
export default {
  name: 'ContextMenu',
  props: {
    isAuthenticated: {
      type: Boolean,
      required: true
    },
    addNewLabel: {
      type: String,
      default: 'Add New Entry'
    },
    addFromMasterLabel: {
      type: String,
      default: 'Add from Profile'
    }
  },
  emits: ['add-new', 'add-from-master'],
  data() {
    return {
      showContextMenu: false
    }
  },
  mounted() {
    // Close context menu when clicking outside
    document.addEventListener('click', this.handleClickOutside)
  },
  beforeUnmount() {
    document.removeEventListener('click', this.handleClickOutside)
  },
  methods: {
    handleButtonClick() {
      if (this.isAuthenticated) {
        this.toggleContextMenu()
      } else {
        this.handleAddNew()
      }
    },

    toggleContextMenu() {
      this.showContextMenu = !this.showContextMenu
    },

    handleClickOutside(event) {
      if (this.$refs.contextMenu && !this.$refs.contextMenu.contains(event.target) && 
          this.$refs.addButton && !this.$refs.addButton.contains(event.target)) {
        this.showContextMenu = false
      }
    },

    handleAddNew() {
      this.$emit('add-new')
      this.showContextMenu = false
    },

    handleAddFromMaster() {
      this.$emit('add-from-master')
      this.showContextMenu = false
    },

    // Add method to handle upload errors
    handleUploadError(error) {
      if (error.status === 404 && error.message?.includes('Entry not found')) {
        // Entry was deleted, refresh the CV data
        this.$emit('refresh-cv-data')
        return {
          success: false,
          message: 'This entry no longer exists. Please refresh the page and try again.',
          shouldRefresh: true
        }
      }
      return {
        success: false,
        message: error.message || 'Upload failed. Please try again.',
        shouldRefresh: false
      }
    }
  }
}
</script>

<style scoped>
.add-button-container {
  position: relative;
  display: inline-block;
}

.context-menu {
  position: absolute;
  top: 100%;
  right: 0;
  background: white;
  border: 1px solid #e5e7eb;
  border-radius: 8px;
  box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04);
  z-index: 50;
  min-width: 200px;
  overflow: hidden;
  animation: contextMenuSlideIn 0.15s ease-out;
}

@keyframes contextMenuSlideIn {
  from {
    opacity: 0;
    transform: translateY(-5px) scale(0.95);
  }
  to {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

.context-menu-item {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  width: 100%;
  padding: 0.75rem 1rem;
  text-align: left;
  background: none;
  border: none;
  color: #374151;
  font-size: 0.875rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.15s ease;
  border-bottom: 1px solid #f3f4f6;
}

.context-menu-item:last-child {
  border-bottom: none;
}

.context-menu-item:hover {
  background: #f8fafc;
  color: #f97316;
}

.context-menu-item svg {
  flex-shrink: 0;
  color: #6b7280;
  transition: color 0.15s ease;
}

.context-menu-item:hover svg {
  color: #f97316;
}

/* Dark mode support */
.dark .context-menu {
  background: #374151;
  border-color: #4b5563;
}

.dark .context-menu-item {
  color: #d1d5db;
  border-bottom-color: #4b5563;
}

.dark .context-menu-item:hover {
  background: #4b5563;
  color: #f97316;
}

.dark .context-menu-item svg {
  color: #9ca3af;
}

.dark .context-menu-item:hover svg {
  color: #f97316;
}
</style>