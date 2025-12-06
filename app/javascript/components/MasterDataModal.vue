<template>
  <div v-if="isOpen" class="modal-overlay" @click="closeModal">
    <div class="master-data-modal" @click.stop>
      <!-- Header -->
      <div class="modal-header">
        <h2 class="modal-title">Add {{ sectionLabels[dataType] }} from Profile</h2>
        <button @click="closeModal" class="modal-close-btn">
          <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
          </svg>
        </button>
      </div>

      <!-- Content -->
      <div class="modal-content">
        <!-- Loading State -->
        <div v-if="isLoading" class="loading-state">
          <div class="loading-spinner"></div>
          <p class="loading-text">Loading your {{ sectionLabels[dataType].toLowerCase() }} data...</p>
        </div>

        <!-- Error State -->
        <div v-else-if="error" class="error-state">
          <svg class="error-icon" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
          </svg>
          <h3 class="error-title">Failed to load {{ sectionLabels[dataType].toLowerCase() }} data</h3>
          <p class="error-message">{{ error }}</p>
          <button @click="fetchMasterData" class="retry-btn">
            Try Again
          </button>
        </div>

        <!-- Data Selection -->
        <div v-else class="data-selection">
          <!-- Selected Items Summary -->
          <div v-if="selectedItems.length > 0" class="selected-summary">
            <div class="summary-content">
              <span class="summary-text">{{ selectedItems.length }} item(s) selected</span>
              <button @click="clearSelection" class="clear-btn">Clear All</button>
            </div>
          </div>

          <!-- Items List -->
          <div class="items-container">
            <div v-if="currentSectionData.length === 0" class="empty-state">
              <svg class="empty-icon" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M20 13V6a2 2 0 00-2-2H6a2 2 0 00-2 2v7m16 0v5a2 2 0 01-2 2H6a2 2 0 01-2-2v-5m16 0h-4m-12 0H4m0 0L8 9m12 4l-4-4"></path>
              </svg>
              <p class="empty-text">No {{ sectionLabels[dataType].toLowerCase() }} entries found in your profile</p>
              <router-link to="/profile" class="add-data-link">
                Add {{ sectionLabels[dataType] }} to Profile
              </router-link>
            </div>

            <div v-else class="items-list">
              <!-- Education Items -->
              <div 
                v-if="dataType === 'education'"
                v-for="item in currentSectionData" 
                :key="item.id"
                class="data-item"
                :class="{ 'selected': selectedItems.includes(item.id) }"
                @click="toggleSelection(item.id)"
              >
                <div class="item-checkbox">
                  <input 
                    type="checkbox" 
                    :checked="selectedItems.includes(item.id)"
                    @click.stop
                    @change="toggleSelection(item.id)"
                    class="checkbox-input"
                  />
                </div>
                <div class="item-content">
                  <h3 class="item-title">{{ item.program_name || 'Program' }} - {{ item.program_type }}</h3>
                  <p class="item-subtitle">{{ item.institution }} • {{ item.location }}</p>
                  <p class="item-dates">
                    {{ formatDate(item.start_month, item.start_year) }} - 
                    {{ item.is_current ? 'Present' : formatDate(item.end_month, item.end_year) }}
                  </p>
                  <div v-if="item.gpa" class="item-detail">
                    <span class="detail-label">GPA:</span> {{ item.gpa }}
                  </div>
                  <div v-if="item.base_bullet_points && item.base_bullet_points.length > 0" class="item-bullets">
                    <ul class="bullet-list">
                      <li v-for="point in item.base_bullet_points.slice(0, 2)" :key="point">{{ point }}</li>
                      <li v-if="item.base_bullet_points.length > 2" class="more-items">
                        ... and {{ item.base_bullet_points.length - 2 }} more
                      </li>
                    </ul>
                  </div>
                </div>
              </div>

              <!-- Experience Items -->
              <div 
                v-if="dataType === 'experience'"
                v-for="item in currentSectionData" 
                :key="item.id"
                class="data-item"
                :class="{ 'selected': selectedItems.includes(item.id) }"
                @click="toggleSelection(item.id)"
              >
                <div class="item-checkbox">
                  <input 
                    type="checkbox" 
                    :checked="selectedItems.includes(item.id)"
                    @click.stop
                    @change="toggleSelection(item.id)"
                    class="checkbox-input"
                  />
                </div>
                <div class="item-content">
                  <h3 class="item-title">{{ item.job_title }}</h3>
                  <p class="item-subtitle">{{ item.company }} • {{ item.location }}</p>
                  <p class="item-dates">
                    {{ formatDate(item.start_month, item.start_year) }} - 
                    {{ item.is_current ? 'Present' : formatDate(item.end_month, item.end_year) }}
                  </p>
                  <div v-if="item.company_description" class="item-detail">
                    {{ item.company_description }}
                  </div>
                  <div v-if="item.base_bullet_points && item.base_bullet_points.length > 0" class="item-bullets">
                    <ul class="bullet-list">
                      <li v-for="point in item.base_bullet_points.slice(0, 2)" :key="point">{{ point }}</li>
                      <li v-if="item.base_bullet_points.length > 2" class="more-items">
                        ... and {{ item.base_bullet_points.length - 2 }} more
                      </li>
                    </ul>
                  </div>
                </div>
              </div>

              <!-- Activities Items -->
              <div 
                v-if="dataType === 'activities'"
                v-for="item in currentSectionData" 
                :key="item.id"
                class="data-item"
                :class="{ 'selected': selectedItems.includes(item.id) }"
                @click="toggleSelection(item.id)"
              >
                <div class="item-checkbox">
                  <input 
                    type="checkbox" 
                    :checked="selectedItems.includes(item.id)"
                    @click.stop
                    @change="toggleSelection(item.id)"
                    class="checkbox-input"
                  />
                </div>
                <div class="item-content">
                  <h3 class="item-title">{{ item.role || item.organization }}</h3>
                  <p class="item-subtitle">{{ item.organization }} • {{ item.activity_type || 'Activity' }}</p>
                  <p class="item-dates">
                    {{ formatDate(item.start_month, item.start_year) }} - 
                    {{ item.is_current ? 'Present' : formatDate(item.end_month, item.end_year) }}
                  </p>
                  <div v-if="item.base_bullet_points && item.base_bullet_points.length > 0" class="item-bullets">
                    <ul class="bullet-list">
                      <li v-for="point in item.base_bullet_points.slice(0, 2)" :key="point">{{ point }}</li>
                      <li v-if="item.base_bullet_points.length > 2" class="more-items">
                        ... and {{ item.base_bullet_points.length - 2 }} more
                      </li>
                    </ul>
                  </div>
                </div>
              </div>

              <!-- Skills Items -->
              <div 
                v-if="dataType === 'skills'"
                v-for="item in currentSectionData" 
                :key="item.id"
                class="data-item"
                :class="{ 'selected': selectedItems.includes(item.id) }"
                @click="toggleSelection(item.id)"
              >
                <div class="item-checkbox">
                  <input 
                    type="checkbox" 
                    :checked="selectedItems.includes(item.id)"
                    @click.stop
                    @change="toggleSelection(item.id)"
                    class="checkbox-input"
                  />
                </div>
                <div class="item-content">
                  <h3 class="item-title">{{ item.category_name || 'Skill Category' }}</h3>
                  <p class="item-subtitle">{{ item.content }}</p>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Footer -->
      <div class="modal-footer">
        <button @click="closeModal" class="btn-cancel">
          Cancel
        </button>
        <button 
          @click="addSelectedItems" 
          :disabled="selectedItems.length === 0"
          class="btn-primary"
        >
          Add {{ selectedItems.length }} Item(s)
        </button>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, computed, watch, onMounted } from 'vue'

export default {
  name: 'MasterDataModal',
  props: {
    isOpen: {
      type: Boolean,
      required: true,
      default: false
    },
    dataType: {
      type: String, // 'education', 'experience', 'activities', 'skills'
      required: true,
      validator: (value) => ['education', 'experience', 'activities', 'skills'].includes(value)
    }
  },
  emits: ['close', 'itemsSelected'],
  setup(props, { emit }) {
    const isLoading = ref(true)
    const error = ref(null)
    const masterData = ref({
      education: [],
      experience: [],
      activities: [],
      skills: []
    })
    
    const activeSection = ref(props.dataType)
    const selectedItems = ref([])

    const sectionLabels = {
      education: 'Education',
      experience: 'Experience',
      activities: 'Activities',
      skills: 'Skills'
    }

    const currentSectionData = computed(() => {
      return masterData.value[activeSection.value] || []
    })

    // CSRF token helper
    const getCSRFToken = () => {
      const meta = document.querySelector('meta[name="csrf-token"]')
      return meta ? meta.getAttribute('content') : null
    }

    // Format date helper
    const formatDate = (month, year) => {
      if (!month || !year) return year || ''
      const monthNames = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ]
      return `${monthNames[parseInt(month) - 1]} ${year}`
    }

    // Fetch master data from API
    const fetchMasterData = async () => {
      try {
        isLoading.value = true
        error.value = null

        const response = await fetch('/api/master_data/all', {
          headers: {
            'Accept': 'application/json',
            'X-CSRF-Token': getCSRFToken()
          }
        })

        const data = await response.json()

        if (data.success) {
          masterData.value = data.data
        } else {
          error.value = data.message || 'Failed to load profile data'
        }
      } catch (err) {
        console.error('Error fetching master data:', err)
        error.value = 'Failed to connect to server. Please check your connection.'
      } finally {
        isLoading.value = false
      }
    }

    // Toggle item selection
    const toggleSelection = (itemId) => {
      const index = selectedItems.value.indexOf(itemId)
      if (index > -1) {
        selectedItems.value.splice(index, 1)
      } else {
        selectedItems.value.push(itemId)
      }
    }

    // Clear all selections
    const clearSelection = () => {
      selectedItems.value = []
    }

    // Add selected items
    const addSelectedItems = () => {
      if (selectedItems.value.length === 0) return
      
      const itemsToAdd = currentSectionData.value.filter(item => 
        selectedItems.value.includes(item.id)
      )
      
      emit('itemsSelected', {
        type: activeSection.value,
        items: itemsToAdd
      })
      
      closeModal()
    }

    // Close modal
    const closeModal = () => {
      selectedItems.value = []
      emit('close')
    }

    // Watch for dataType changes
    watch(() => props.dataType, (newType) => {
      activeSection.value = newType
      selectedItems.value = []
    })

    // Fetch data when modal opens
    watch(() => props.isOpen, (isOpen) => {
      if (isOpen) {
        fetchMasterData()
      } else {
        selectedItems.value = []
      }
    })

    return {
      isLoading,
      error,
      masterData,
      activeSection,
      selectedItems,
      sectionLabels,
      currentSectionData,
      fetchMasterData,
      toggleSelection,
      clearSelection,
      addSelectedItems,
      closeModal,
      formatDate
    }
  }
}
</script>

<style scoped>
.modal-overlay {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background-color: rgba(0, 0, 0, 0.5);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 1000;
  padding: 1rem;
}

.master-data-modal {
  background: white;
  border-radius: 12px;
  min-width: 50%;
  max-width: 900px;
  max-height: 90vh;
  display: flex;
  flex-direction: column;
  box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);
  animation: modalSlideIn 0.2s ease-out;
}

@keyframes modalSlideIn {
  from {
    opacity: 0;
    transform: scale(0.95) translateY(-10px);
  }
  to {
    opacity: 1;
    transform: scale(1) translateY(0);
  }
}

.modal-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 1.5rem 2rem;
  border-bottom: 1px solid #e5e7eb;
}

.modal-title {
  font-size: 1.5rem;
  font-weight: 700;
  color: #111827;
  margin: 0;
}

.modal-close-btn {
  background: none;
  border: none;
  cursor: pointer;
  color: #6b7280;
  transition: color 0.2s ease;
  padding: 0.5rem;
  border-radius: 0.5rem;
}

.modal-close-btn:hover {
  color: #374151;
  background: #f3f4f6;
}

.modal-content {
  flex: 1;
  overflow: hidden;
  display: flex;
  flex-direction: column;
  min-height: 0; /* Important: allows flex children to shrink */
  margin: 8px 32px;
  align-self: center;
  min-width: 80%;
}

.loading-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 4rem 2rem;
}

.loading-spinner {
  width: 2rem;
  height: 2rem;
  border: 3px solid #f3f4f6;
  border-top: 3px solid #f97316;
  border-radius: 50%;
  animation: spin 1s linear infinite;
  margin-bottom: 1rem;
}

@keyframes spin {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}

.loading-text {
  color: #6b7280;
  font-size: 1rem;
}

.error-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 4rem 2rem;
  text-align: center;
}

.error-icon {
  width: 3rem;
  height: 3rem;
  color: #ef4444;
  margin-bottom: 1rem;
}

.error-title {
  font-size: 1.25rem;
  font-weight: 600;
  color: #111827;
  margin-bottom: 0.5rem;
}

.error-message {
  color: #6b7280;
  margin-bottom: 1.5rem;
}

.retry-btn {
  background: #f97316;
  color: white;
  border: none;
  border-radius: 6px;
  padding: 0.75rem 1.5rem;
  font-weight: 500;
  cursor: pointer;
  transition: background-color 0.2s ease;
}

.retry-btn:hover {
  background: #ea580c;
}

.data-selection {
  display: flex;
  flex-direction: column;
  min-height: 0; /* Important: allows flex children to shrink */
  flex: 1;
}

.selected-summary {
  padding: 1rem 2rem;
  background: #fef3c7;
  border-bottom: 1px solid #fbbf24;
}

.summary-content {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.summary-text {
  color: #92400e;
  font-weight: 500;
}

.clear-btn {
  background: none;
  border: none;
  color: #dc2626;
  font-weight: 500;
  cursor: pointer;
  text-decoration: underline;
}

.items-container {
  flex: 1;
  overflow-y: auto;
  min-height: 0; /* Important: enables scrolling in flex containers */
  padding: 1rem 0 2rem 0;
  width: 100%;
}

.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 4rem 2rem;
  text-align: center;
}

.empty-icon {
  width: 3rem;
  height: 3rem;
  color: #9ca3af;
  margin-bottom: 1rem;
}

.empty-text {
  color: #6b7280;
  font-size: 1rem;
  margin-bottom: 1.5rem;
}

.add-data-link {
  color: #f97316;
  font-weight: 500;
  text-decoration: none;
  padding: 0.75rem 1.5rem;
  border: 1px solid #f97316;
  border-radius: 6px;
  transition: all 0.2s ease;
}

.add-data-link:hover {
  background: #f97316;
  color: white;
}

.items-list {
  display: flex;
  flex-direction: column;
  gap: 1rem;
  width: 100%;
  padding: 0 1.5rem;
}

.data-item {
  display: flex;
  align-items: flex-start;
  gap: 1.5rem;
  padding: 2rem;
  border: 1px solid #e5e7eb;
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.2s ease;
  width: 100%;
}

.data-item:hover {
  box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
  border-color: #d1d5db;
}

.data-item.selected {
  border-color: #f97316;
  background: #fff7ed;
}

.item-checkbox {
  flex-shrink: 0;
  margin-top: 0.25rem;
}

.checkbox-input {
  width: 1rem;
  height: 1rem;
  color: #f97316;
  border: 1px solid #d1d5db;
  border-radius: 4px;
  cursor: pointer;
}

.item-content {
  flex: 1;
}

.item-title {
  font-size: 1.125rem;
  font-weight: 600;
  color: #111827;
  margin-bottom: 0.5rem;
}

.item-subtitle {
  color: #6b7280;
  margin-bottom: 0.5rem;
}

.item-dates {
  color: #6b7280;
  font-size: 0.875rem;
  margin-bottom: 0.75rem;
}

.item-detail {
  color: #374151;
  margin-bottom: 0.75rem;
}

.detail-label {
  font-weight: 500;
}

.item-bullets {
  margin-top: 0.75rem;
}

.bullet-list {
  list-style: none;
  padding: 0;
  margin: 0;
}

.bullet-list li {
  position: relative;
  padding-left: 1.25rem;
  margin-bottom: 0.25rem;
  color: #374151;
  font-size: 0.875rem;
  line-height: 1.4;
}

.bullet-list li:before {
  content: '•';
  position: absolute;
  left: 0;
  color: #6b7280;
}

.more-items {
  color: #6b7280 !important;
  font-style: italic;
}

.modal-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 1.5rem 2rem;
  border-top: 1px solid #e5e7eb;
  background: #f9fafb;
  border-radius: 0 0 12px 12px;
}

.btn-cancel {
  background: white;
  border: 1px solid #d1d5db;
  color: #374151;
  padding: 0.75rem 1.5rem;
  border-radius: 6px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.2s ease;
}

.btn-cancel:hover {
  background: #f9fafb;
  border-color: #9ca3af;
}

.btn-primary {
  background: #f97316;
  color: white;
  border: none;
  padding: 0.75rem 1.5rem;
  border-radius: 6px;
  font-weight: 500;
  cursor: pointer;
  transition: background-color 0.2s ease;
}

.btn-primary:hover:not(:disabled) {
  background: #ea580c;
}

.btn-primary:disabled {
  background: #9ca3af;
  cursor: not-allowed;
}

/* Dark mode support */
.dark .master-data-modal {
  background: #1f2937;
}

.dark .modal-title {
  color: #f9fafb;
}

.dark .modal-close-btn {
  color: #9ca3af;
}

.dark .modal-close-btn:hover {
  color: #d1d5db;
  background: #374151;
}

.dark .filter-tabs {
  border-bottom-color: #4b5563;
}

.dark .filter-tab {
  color: #9ca3af;
}

.dark .filter-tab.active {
  color: #f97316;
}

.dark .filter-tab:hover:not(.active) {
  color: #d1d5db;
}

.dark .count-badge {
  background: #374151;
  color: #9ca3af;
}

.dark .filter-tab.active .count-badge {
  background: #92400e;
  color: #fed7aa;
}

.dark .data-item {
  border-color: #4b5563;
  background: #1f2937;
}

.dark .data-item:hover {
  border-color: #6b7280;
}

.dark .data-item.selected {
  border-color: #f97316;
  background: #451a03;
}

.dark .item-title {
  color: #f9fafb;
}

.dark .item-subtitle,
.dark .item-dates {
  color: #9ca3af;
}

.dark .item-detail {
  color: #d1d5db;
}

.dark .bullet-list li {
  color: #d1d5db;
}

.dark .more-items {
  color: #9ca3af !important;
}

.dark .modal-footer {
  border-top-color: #4b5563;
  background: #374151;
}

.dark .btn-cancel {
  background: #1f2937;
  border-color: #4b5563;
  color: #d1d5db;
}

.dark .btn-cancel:hover {
  background: #111827;
  border-color: #6b7280;
}
</style>