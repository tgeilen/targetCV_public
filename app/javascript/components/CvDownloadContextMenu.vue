<template>
  <div class="download-button-container">
    <button 
      type="button" 
      @click="handleButtonClick" 
      class="btn-primary"
      :disabled="isPdfGenerating || isFormEmpty"
      ref="downloadButton"
    >
      <span v-if="isPdfGenerating" class="flex items-center">
        <svg class="inline w-4 h-4 mr-2 animate-spin" fill="none" viewBox="0 0 24 24">
          <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
          <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
        </svg>
        <!-- Mobile: Shorter text -->
        <span class="sm:hidden">Creating...</span>
        <!-- Desktop: Full text -->
        <span class="hidden sm:inline">Generating...</span>
      </span>
      <span v-else class="flex items-center">
        <!-- Mobile: Show only icon -->
        <svg class="w-5 h-5 sm:hidden" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
        </svg>
        <!-- Desktop: Show icon + text -->
        <span class="hidden sm:flex sm:items-center">
          <svg class="inline w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
          </svg>
          Download CV
        </span>
      </span>
    </button>
    
    <!-- Context Menu - Only show if authenticated and has references -->
    <div 
      v-if="showContextMenu && shouldShowContextMenu" 
      class="context-menu"
      ref="contextMenu"
      @click.stop
    >
      <button 
        type="button" 
        @click="handleCvOnlyDownload" 
        class="context-menu-item"
      >
        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
        </svg>
        CV Only
      </button>
      
      <button 
        type="button" 
        @click="handleCvWithReferencesDownload" 
        class="context-menu-item"
        :disabled="!effectiveHasReferences"
      >
        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.172 7l-6.586 6.586a2 2 0 102.828 2.828l6.414-6.586a4 4 0 00-5.656-5.656l-6.415 6.585a6 6 0 108.486 8.486L20.5 13"></path>
        </svg>
        <span class="flex flex-col items-start">
          <span>CV with References</span>
          <span v-if="effectiveReferencesInfo" class="text-xs text-gray-500 font-normal">
            {{ effectiveReferencesInfo.total }} document{{ effectiveReferencesInfo.total !== 1 ? 's' : '' }}
          </span>
        </span>
      </button>
    </div>
  </div>
</template>

<script>
// Import directly from the file for consistency
import { GLOBAL_hasReferences, GLOBAL_referencesInfo } from '../composables/useCvWithReferences.js'

export default {
  name: 'CvDownloadContextMenu',
  props: {
    isPdfGenerating: {
      type: Boolean,
      default: false
    },
    isFormEmpty: {
      type: Boolean,
      default: true
    },
    isAuthenticated: {
      type: Boolean,
      required: true
    },
    cvId: {
      type: [String, Number],
      default: null
    },
    hasReferences: {
      type: Boolean,
      default: false
    },
    referencesInfo: {
      type: Object,
      default: () => null
    }
  },
  emits: ['download-cv-only', 'download-cv-with-references'],
  setup() {
    // Use the global state variables directly
    return {
      GLOBAL_hasReferences,
      GLOBAL_referencesInfo
    }
  },
  data() {
    return {
      showContextMenu: false
    }
  },
  computed: {
    shouldShowContextMenu() {
      // Check both props and the window-level flag
      const hasRefs = this.hasReferences === true || 
                     (this.referencesInfo && this.referencesInfo.total > 0) ||
                     (typeof window !== 'undefined' && window.CV_HAS_REFERENCES === true);
      
      console.log('[CvDownloadContextMenu] Auth:', this.isAuthenticated, 
                 'Props Has Refs:', this.hasReferences,
                 'Window Has Refs:', (typeof window !== 'undefined' && window.CV_HAS_REFERENCES === true),
                 'Final Has Refs:', hasRefs);
      
      return this.isAuthenticated && hasRefs;
    },
    
    effectiveHasReferences() {
      // Also check the window flag here for the "CV with References" button
      return this.GLOBAL_hasReferences?.value === true || 
            this.hasReferences === true || 
            (typeof window !== 'undefined' && window.CV_HAS_REFERENCES === true);
    },
    
    effectiveReferencesInfo() {
      return this.GLOBAL_referencesInfo?.value || this.referencesInfo;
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
      // Always check for window-level flag first
      if (typeof window !== 'undefined' && window.CV_HAS_REFERENCES === true) {
        console.log('🔍 Window flag detected, showing context menu')
        this.showContextMenu = true
        return
      }
      
      if (this.shouldShowContextMenu) {
        this.toggleContextMenu()
      } else {
        // Direct download for non-authenticated users or users without references
        this.handleCvOnlyDownload()
      }
    },

    toggleContextMenu() {
      this.showContextMenu = !this.showContextMenu
    },

    handleClickOutside(event) {
      if (this.$refs.contextMenu && !this.$refs.contextMenu.contains(event.target) && 
          this.$refs.downloadButton && !this.$refs.downloadButton.contains(event.target)) {
        this.showContextMenu = false
      }
    },

    handleCvOnlyDownload() {
      this.$emit('download-cv-only')
      this.showContextMenu = false
    },

    handleCvWithReferencesDownload() {
      if (this.effectiveHasReferences) {
        this.$emit('download-cv-with-references')
        this.showContextMenu = false
      }
    }
  }
}
</script>

<style scoped>
.download-button-container {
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
  min-width: 220px;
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

.context-menu-item:hover:not(:disabled) {
  background: #f8fafc;
  color: #f97316;
}

.context-menu-item:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.context-menu-item svg {
  flex-shrink: 0;
  color: #6b7280;
  transition: color 0.15s ease;
}

.context-menu-item:hover:not(:disabled) svg {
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

.dark .context-menu-item:hover:not(:disabled) {
  background: #4b5563;
  color: #f97316;
}

.dark .context-menu-item svg {
  color: #9ca3af;
}

.dark .context-menu-item:hover:not(:disabled) svg {
  color: #f97316;
}
</style>