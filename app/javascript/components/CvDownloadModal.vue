<template>
  <div v-if="isVisible" class="fixed inset-0 z-50 overflow-y-auto">
    <div class="flex items-center justify-center min-h-screen pt-4 px-4 pb-20 text-center sm:block sm:p-0">
      <!-- Background overlay -->
      <div 
        class="fixed inset-0 bg-gray-500 bg-opacity-75 transition-opacity"
        @click="closeModal"
      ></div>

      <!-- Modal content -->
      <div class="inline-block align-bottom bg-white dark:bg-gray-800 rounded-lg text-left overflow-hidden shadow-xl transform transition-all sm:my-8 sm:align-middle sm:max-w-lg sm:w-full">
        <div class="bg-white dark:bg-gray-800 px-4 pt-5 pb-4 sm:p-6 sm:pb-4">
          <!-- Header -->
          <div class="sm:flex sm:items-start">
            <div class="mx-auto flex-shrink-0 flex items-center justify-center h-12 w-12 rounded-full bg-orange-100 dark:bg-orange-900 sm:mx-0 sm:h-10 sm:w-10">
              <svg class="h-6 w-6 text-orange-600 dark:text-orange-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
              </svg>
            </div>
            <div class="mt-3 text-center sm:mt-0 sm:ml-4 sm:text-left flex-1">
              <h3 class="text-lg leading-6 font-medium text-gray-900 dark:text-white">
                Download CV
              </h3>
              <div class="mt-2">
                <p class="text-sm text-gray-500 dark:text-gray-400">
                  Choose how you'd like to download your CV
                </p>
              </div>
            </div>
            <!-- Close button -->
            <div class="absolute top-0 right-0 pt-4 pr-4">
              <button
                @click="closeModal"
                class="bg-white dark:bg-gray-800 rounded-md text-gray-400 hover:text-gray-600 dark:hover:text-gray-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-orange-500"
              >
                <svg class="h-6 w-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
                </svg>
              </button>
            </div>
          </div>

          <!-- Options -->
          <div class="mt-6 space-y-4">
            <!-- CV Only Option -->
            <div 
              @click="selectOption('cv-only')"
              :class="[
                'relative rounded-lg border p-4 cursor-pointer transition-all duration-200',
                selectedOption === 'cv-only' 
                  ? 'border-orange-500 bg-orange-50 dark:bg-orange-900/20' 
                  : 'border-gray-300 dark:border-gray-600 hover:border-orange-300 dark:hover:border-orange-700'
              ]"
            >
              <div class="flex items-start">
                <div class="flex items-center h-5">
                  <input
                    type="radio"
                    :checked="selectedOption === 'cv-only'"
                    class="focus:ring-orange-500 h-4 w-4 text-orange-600 border-gray-300"
                    readonly
                  />
                </div>
                <div class="ml-3">
                  <div class="text-sm font-medium text-gray-900 dark:text-white">
                    CV Only
                  </div>
                  <div class="text-sm text-gray-500 dark:text-gray-400">
                    Download just your CV as a PDF
                  </div>
                  <div class="mt-1 text-xs text-gray-400 dark:text-gray-500">
                    Standard single-page CV format
                  </div>
                </div>
              </div>
            </div>

            <!-- CV with References Option -->
            <div 
              @click="selectOption('cv-with-references')"
              :class="[
                'relative rounded-lg border p-4 cursor-pointer transition-all duration-200',
                selectedOption === 'cv-with-references' 
                  ? 'border-orange-500 bg-orange-50 dark:bg-orange-900/20' 
                  : 'border-gray-300 dark:border-gray-600 hover:border-orange-300 dark:hover:border-orange-700',
                !hasReferences ? 'opacity-50 cursor-not-allowed' : ''
              ]"
              :disabled="!hasReferences"
            >
              <div class="flex items-start">
                <div class="flex items-center h-5">
                  <input
                    type="radio"
                    :checked="selectedOption === 'cv-with-references'"
                    :disabled="!hasReferences"
                    class="focus:ring-orange-500 h-4 w-4 text-orange-600 border-gray-300"
                    readonly
                  />
                </div>
                <div class="ml-3">
                  <div class="text-sm font-medium text-gray-900 dark:text-white">
                    CV with References
                    <span v-if="!hasReferences" class="text-red-500 text-xs ml-1">(Not available)</span>
                  </div>
                  <div class="text-sm text-gray-500 dark:text-gray-400">
                    Download your CV with all reference documents attached
                  </div>
                  <div v-if="hasReferences" class="mt-1 text-xs text-gray-400 dark:text-gray-500">
                    Includes {{ referencesInfo.total_references }} reference document{{ referencesInfo.total_references !== 1 ? 's' : '' }}
                  </div>
                  <div v-else class="mt-1 text-xs text-red-400">
                    No reference documents found for this CV
                  </div>
                  
                  <!-- References breakdown -->
                  <div v-if="hasReferences && referencesInfo.references_by_section" class="mt-2 text-xs text-gray-500 dark:text-gray-400">
                    <div v-if="referencesInfo.references_by_section.experience > 0" class="inline-block mr-3">
                      Experience: {{ referencesInfo.references_by_section.experience }}
                    </div>
                    <div v-if="referencesInfo.references_by_section.education > 0" class="inline-block mr-3">
                      Education: {{ referencesInfo.references_by_section.education }}
                    </div>
                    <div v-if="referencesInfo.references_by_section.activities > 0" class="inline-block">
                      Activities: {{ referencesInfo.references_by_section.activities }}
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- Progress indicator -->
          <div v-if="isGenerating" class="mt-6 bg-gray-50 dark:bg-gray-700 rounded-lg p-4">
            <div class="flex items-center">
              <div class="animate-spin rounded-full h-4 w-4 border-b-2 border-orange-500"></div>
              <div class="ml-3 text-sm text-gray-600 dark:text-gray-300">
                {{ progress || 'Generating your CV...' }}
              </div>
            </div>
          </div>

          <!-- Error message -->
          <div v-if="error" class="mt-4 bg-red-50 dark:bg-red-900/20 border border-red-200 dark:border-red-700 rounded-md p-3">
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
        </div>

        <!-- Action buttons -->
        <div class="bg-gray-50 dark:bg-gray-700 px-4 py-3 sm:px-6 sm:flex sm:flex-row-reverse">
          <button
            @click="handleDownload"
            :disabled="!selectedOption || isGenerating"
            class="w-full inline-flex justify-center rounded-md border border-transparent shadow-sm px-4 py-2 bg-orange-600 text-base font-medium text-white hover:bg-orange-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-orange-500 sm:ml-3 sm:w-auto sm:text-sm disabled:opacity-50 disabled:cursor-not-allowed"
          >
            <span v-if="isGenerating" class="flex items-center">
              <svg class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              Generating...
            </span>
            <span v-else>
              Download {{ selectedOption === 'cv-with-references' ? 'CV with References' : 'CV' }}
            </span>
          </button>
          <button
            @click="closeModal"
            :disabled="isGenerating"
            class="mt-3 w-full inline-flex justify-center rounded-md border border-gray-300 dark:border-gray-600 shadow-sm px-4 py-2 bg-white dark:bg-gray-800 text-base font-medium text-gray-700 dark:text-gray-300 hover:bg-gray-50 dark:hover:bg-gray-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-orange-500 sm:mt-0 sm:ml-3 sm:w-auto sm:text-sm disabled:opacity-50 disabled:cursor-not-allowed"
          >
            Cancel
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, watch } from 'vue'
import { useCvWithReferences } from '../composables/useCvWithReferences.js'

const props = defineProps({
  isVisible: {
    type: Boolean,
    default: false
  },
  cvData: {
    type: Object,
    required: true
  },
  cvId: {
    type: [String, Number],
    default: null
  },
  previewElement: {
    type: Object,
    default: null
  }
})

const emit = defineEmits(['close', 'download-complete'])

const selectedOption = ref('cv-only')
const referencesInfo = ref(null)
const hasReferences = computed(() => referencesInfo.value?.has_references || false)

// Use the CV with references composable
const {
  isGenerating,
  error,
  progress,
  checkCvReferences,
  generateCvWithReferences,
  generateCvPdf
} = useCvWithReferences()

// Check for references when modal opens
watch(() => props.isVisible, async (isVisible) => {
  if (isVisible && props.cvId) {
    try {
      referencesInfo.value = await checkCvReferences(props.cvId)
      
      // Auto-select CV with references if available
      if (hasReferences.value) {
        selectedOption.value = 'cv-with-references'
      }
    } catch (err) {
      console.error('Error checking references:', err)
    }
  }
})

const selectOption = (option) => {
  if (option === 'cv-with-references' && !hasReferences.value) {
    return // Don't allow selection if no references
  }
  selectedOption.value = option
}

const handleDownload = async () => {
  if (!selectedOption.value) return

  try {
    if (selectedOption.value === 'cv-only') {
      // Use existing CV generation logic
      await generateCvOnly()
    } else if (selectedOption.value === 'cv-with-references') {
      // Use new CV with references logic
      const result = await generateCvWithReferences(props.cvData, props.cvId)
      if (result.success) {
        emit('download-complete', {
          type: 'cv-with-references',
          fileName: result.fileName,
          referencesInfo: result.referencesInfo
        })
        closeModal()
      }
    }
  } catch (err) {
    console.error('Download failed:', err)
  }
}

const generateCvOnly = async () => {
  // Use the preview element if provided, otherwise fall back to finding it
  const cvPreviewElement = props.previewElement || 
                           document.querySelector('.cv-preview') || 
                           document.querySelector('#cv-preview') ||
                           document.querySelector('[data-cv-preview]')
  
  if (!cvPreviewElement) {
    throw new Error('CV preview element not found')
  }

  try {
    const pdfBlob = await generateCvPdf(props.cvData, {
      element: cvPreviewElement
    })
    
    const fileName = `CV_${(props.cvData.personalInfo?.fullName || 'Untitled').replace(/[^a-zA-Z0-9]/g, '_')}.pdf`
    
    // Download the PDF
    const url = URL.createObjectURL(pdfBlob)
    const a = document.createElement('a')
    a.href = url
    a.download = fileName
    document.body.appendChild(a)
    a.click()
    document.body.removeChild(a)
    URL.revokeObjectURL(url)
    
    emit('download-complete', {
      type: 'cv-only',
      fileName
    })
    closeModal()
  } catch (error) {
    console.error('Error generating CV PDF:', error)
    throw error
  }
}

const closeModal = () => {
  if (!isGenerating.value) {
    selectedOption.value = 'cv-only'
    referencesInfo.value = null
    emit('close')
  }
}
</script>