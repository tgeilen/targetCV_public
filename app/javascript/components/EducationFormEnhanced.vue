<template>
  <section class="form-section">
    <h2 class="section-title">Education</h2>
    
    <!-- Master Data Selection for Authenticated Users -->
    <div v-if="isAuthenticated && masterEducation.length > 0" class="master-data-section">
      <div class="flex items-center justify-between mb-4">
        <h3 class="text-sm font-medium text-gray-700 dark:text-gray-300">
          Add from Your Profile Education ({{ filteredMasterEducation.length }}/{{ masterEducation.length }})
        </h3>
        <button 
          @click="showMasterData = !showMasterData"
          class="text-blue-600 dark:text-blue-400 hover:text-blue-800 dark:hover:text-blue-300 text-sm font-medium"
        >
          {{ showMasterData ? 'Hide' : 'Show' }} Saved Entries
        </button>
      </div>
      
      <div v-if="showMasterData" class="space-y-3">
        <!-- Search/Filter -->
        <div class="flex flex-col sm:flex-row gap-3">
          <div class="flex-1">
            <input
              v-model="searchQuery"
              type="text"
              placeholder="Search by institution, program, or location..."
              class="form-input text-sm"
            />
          </div>
          <div class="sm:w-48">
            <select v-model="filterType" class="form-input text-sm">
              <option value="">All degree types</option>
              <option value="Bachelor's">Bachelor's</option>
              <option value="Master's">Master's</option>
              <option value="PhD">PhD</option>
              <option value="MBA">MBA</option>
              <option value="Certificate">Certificate</option>
            </select>
          </div>
        </div>

        <!-- Master Education Grid -->
        <div class="grid grid-cols-1 lg:grid-cols-2 gap-3 max-h-80 overflow-y-auto">
          <div 
            v-for="entry in filteredMasterEducation" 
            :key="entry.id"
            class="master-entry-card group"
            @click="addFromMaster(entry)"
          >
            <div class="flex items-start justify-between">
              <div class="flex-1 min-w-0">
                <div class="master-entry-title">
                  {{ entry.program_name || entry.program_type }}
                </div>
                <div class="master-entry-subtitle">
                  {{ entry.institution }}
                </div>
                <div class="text-xs text-gray-500 dark:text-gray-400 mt-1">
                  {{ entry.location }} • {{ formatDateRange(entry) }}
                </div>
                <div v-if="entry.gpa" class="text-xs text-blue-600 dark:text-blue-400 mt-1">
                  GPA: {{ entry.gpa }}
                </div>
                <div v-if="entry.base_bullet_points && entry.base_bullet_points.length > 0" 
                     class="text-xs text-gray-500 dark:text-gray-400 mt-2">
                  {{ entry.base_bullet_points.length }} achievement{{ entry.base_bullet_points.length === 1 ? '' : 's' }}
                </div>
              </div>
              <div class="ml-3 flex-shrink-0">
                <button 
                  class="add-from-master-btn opacity-70 group-hover:opacity-100 transition-opacity"
                  title="Add to CV"
                >
                  <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6"/>
                  </svg>
                </button>
              </div>
            </div>
          </div>
        </div>
        
        <div v-if="filteredMasterEducation.length === 0" class="text-center py-8 text-gray-500 dark:text-gray-400">
          No education entries match your search criteria.
        </div>
      </div>
    </div>

    <!-- Current Education Entries -->
    <div class="space-y-6">
      <div v-for="(education, index) in educationList" :key="index" class="education-entry">
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-medium text-gray-800 dark:text-gray-200">
            Education {{ index + 1 }}
            <span v-if="education.masterId" class="text-sm text-blue-600 dark:text-blue-400 font-normal ml-2">
              (From saved entry)
            </span>
          </h3>
          <button
            v-if="educationList.length > 1"
            type="button"
            @click="removeEducation(index)"
            class="text-red-600 hover:text-red-800 dark:text-red-400 dark:hover:text-red-300 text-sm font-medium"
          >
            Remove
          </button>
        </div>

        <div class="form-grid">
          <div class="form-group">
            <label :for="`institution-${index}`" class="form-label">Institution</label>
            <input
              :id="`institution-${index}`"
              type="text"
              :value="education.institution"
              @input="updateEducation(index, 'institution', $event.target.value)"
              class="form-input"
              placeholder="Harvard University"
              required
            />
          </div>

          <div class="form-group">
            <label :for="`location-${index}`" class="form-label">Location</label>
            <input
              :id="`location-${index}`"
              type="text"
              :value="education.location"
              @input="updateEducation(index, 'location', $event.target.value)"
              class="form-input"
              placeholder="Cambridge, MA"
            />
          </div>

          <div class="form-group">
            <label :for="`program-name-${index}`" class="form-label">Program Name</label>
            <input
              :id="`program-name-${index}`"
              type="text"
              :value="education.programName"
              @input="updateEducation(index, 'programName', $event.target.value)"
              class="form-input"
              placeholder="Bachelor of Arts in Economics"
              required
            />
          </div>

          <div class="form-group">
            <label :for="`program-type-${index}`" class="form-label">Degree Type</label>
            <select
              :id="`program-type-${index}`"
              :value="education.programType"
              @change="updateEducation(index, 'programType', $event.target.value)"
              class="form-input"
            >
              <option value="">Select degree type</option>
              <option value="Bachelor's">Bachelor's</option>
              <option value="Master's">Master's</option>
              <option value="PhD">PhD</option>
              <option value="MBA">MBA</option>
              <option value="Certificate">Certificate</option>
              <option value="Other">Other</option>
            </select>
          </div>

          <div class="form-group">
            <label :for="`start-month-${index}`" class="form-label">Start Date</label>
            <div class="flex space-x-2">
              <select
                :id="`start-month-${index}`"
                :value="education.startMonth"
                @change="updateEducation(index, 'startMonth', $event.target.value)"
                class="form-input flex-1"
              >
                <option value="">Month</option>
                <option value="01">January</option>
                <option value="02">February</option>
                <option value="03">March</option>
                <option value="04">April</option>
                <option value="05">May</option>
                <option value="06">June</option>
                <option value="07">July</option>
                <option value="08">August</option>
                <option value="09">September</option>
                <option value="10">October</option>
                <option value="11">November</option>
                <option value="12">December</option>
              </select>
              <input
                type="number"
                :value="education.startYear"
                @input="updateEducation(index, 'startYear', $event.target.value)"
                class="form-input flex-1"
                placeholder="2020"
                min="1950"
                max="2030"
              />
            </div>
          </div>

          <div class="form-group">
            <label :for="`end-date-${index}`" class="form-label">End Date</label>
            <div class="flex space-x-2">
              <select
                :value="education.endMonth"
                @change="updateEducation(index, 'endMonth', $event.target.value)"
                class="form-input flex-1"
                :disabled="education.isCurrent"
              >
                <option value="">Month</option>
                <option value="01">January</option>
                <option value="02">February</option>
                <option value="03">March</option>
                <option value="04">April</option>
                <option value="05">May</option>
                <option value="06">June</option>
                <option value="07">July</option>
                <option value="08">August</option>
                <option value="09">September</option>
                <option value="10">October</option>
                <option value="11">November</option>
                <option value="12">December</option>
              </select>
              <input
                type="number"
                :value="education.endYear"
                @input="updateEducation(index, 'endYear', $event.target.value)"
                class="form-input flex-1"
                placeholder="2024"
                min="1950"
                max="2030"
                :disabled="education.isCurrent"
              />
            </div>
            <div class="mt-2">
              <label class="inline-flex items-center">
                <input
                  type="checkbox"
                  :checked="education.isCurrent"
                  @change="updateEducation(index, 'isCurrent', $event.target.checked)"
                  class="form-checkbox"
                />
                <span class="ml-2 text-sm text-gray-700 dark:text-gray-300">Currently enrolled</span>
              </label>
            </div>
          </div>

          <div class="form-group">
            <label :for="`gpa-${index}`" class="form-label">GPA (optional)</label>
            <input
              :id="`gpa-${index}`"
              type="text"
              :value="education.gpa"
              @input="updateEducation(index, 'gpa', $event.target.value)"
              class="form-input"
              placeholder="3.8/4.0"
            />
          </div>
        </div>

        <!-- Bullet Points -->
        <div class="form-group mt-4">
          <label class="form-label">Key Achievements & Activities</label>
          <div v-for="(point, pointIndex) in education.bulletPoints" :key="pointIndex" class="flex items-start space-x-2 mb-2">
            <textarea
              :value="point"
              @input="updateBulletPoint(index, pointIndex, $event.target.value)"
              class="form-textarea flex-1"
              placeholder="Graduated Summa Cum Laude with 3.9 GPA"
              rows="2"
            ></textarea>
            <button
              v-if="education.bulletPoints.length > 1"
              type="button"
              @click="removeBulletPoint(index, pointIndex)"
              class="text-red-600 hover:text-red-800 dark:text-red-400 dark:hover:text-red-300 mt-2"
            >
              ×
            </button>
          </div>
          <button
            type="button"
            @click="addBulletPoint(index)"
            class="btn-secondary-sm mt-2"
          >
            Add Achievement
          </button>
        </div>
      </div>
    </div>

    <!-- Add Education Button -->
    <div class="flex justify-center mt-6">
      <button
        type="button"
        @click="addEducation"
        class="btn-secondary"
      >
        Add Another Education
      </button>
    </div>
  </section>
</template>

<script>
import { ref, computed } from 'vue'

export default {
  name: 'EducationFormEnhanced',
  props: {
    educationList: {
      type: Array,
      required: true
    },
    isAuthenticated: {
      type: Boolean,
      default: false
    },
    masterEducation: {
      type: Array,
      default: () => []
    }
  },
  emits: ['update:education-list', 'add-from-master'],
  setup(props, { emit }) {
    const showMasterData = ref(true)
    const searchQuery = ref('')
    const filterType = ref('')

    const filteredMasterEducation = computed(() => {
      let filtered = props.masterEducation

      // Apply search filter
      if (searchQuery.value) {
        const query = searchQuery.value.toLowerCase()
        filtered = filtered.filter(entry => 
          (entry.institution?.toLowerCase().includes(query)) ||
          (entry.program_name?.toLowerCase().includes(query)) ||
          (entry.location?.toLowerCase().includes(query)) ||
          (entry.field_of_study?.toLowerCase().includes(query))
        )
      }

      // Apply type filter
      if (filterType.value) {
        filtered = filtered.filter(entry => entry.program_type === filterType.value)
      }

      return filtered
    })

    const updateEducation = (index, field, value) => {
      const updated = [...props.educationList]
      updated[index] = { ...updated[index], [field]: value }
      
      // Clear end date if currently enrolled
      if (field === 'isCurrent' && value) {
        updated[index].endMonth = ''
        updated[index].endYear = ''
      }
      
      emit('update:education-list', updated)
    }

    const updateBulletPoint = (eduIndex, pointIndex, value) => {
      const updated = [...props.educationList]
      updated[eduIndex].bulletPoints[pointIndex] = value
      emit('update:education-list', updated)
    }

    const addBulletPoint = (index) => {
      const updated = [...props.educationList]
      updated[index].bulletPoints.push('')
      emit('update:education-list', updated)
    }

    const removeBulletPoint = (eduIndex, pointIndex) => {
      const updated = [...props.educationList]
      updated[eduIndex].bulletPoints.splice(pointIndex, 1)
      emit('update:education-list', updated)
    }

    const addEducation = () => {
      const newEducation = {
        institution: '',
        location: '',
        startMonth: '',
        startYear: '',
        endMonth: '',
        endYear: '',
        programName: '',
        programType: '',
        gpa: '',
        bulletPoints: [''],
        isCurrent: false
      }
      emit('update:education-list', [...props.educationList, newEducation])
    }

    const removeEducation = (index) => {
      const updated = [...props.educationList]
      updated.splice(index, 1)
      emit('update:education-list', updated)
    }

    const addFromMaster = (masterEntry) => {
      emit('add-from-master', masterEntry)
      // Provide visual feedback
      showMasterData.value = false
      setTimeout(() => {
        showMasterData.value = true
      }, 100)
    }

    const formatDateRange = (entry) => {
      const start = entry.start_month && entry.start_year 
        ? `${entry.start_month}/${entry.start_year}` 
        : 'Start date not set'
      
      if (entry.is_current) {
        return `${start} - Present`
      }
      
      const end = entry.end_month && entry.end_year 
        ? `${entry.end_month}/${entry.end_year}` 
        : 'End date not set'
      
      return `${start} - ${end}`
    }

    return {
      showMasterData,
      searchQuery,
      filterType,
      filteredMasterEducation,
      updateEducation,
      updateBulletPoint,
      addBulletPoint,
      removeBulletPoint,
      addEducation,
      removeEducation,
      addFromMaster,
      formatDateRange
    }
  }
}
</script>

<style scoped>
.master-data-section {
  @apply bg-gradient-to-r from-blue-50 to-indigo-50 dark:from-blue-900/20 dark:to-indigo-900/20 border border-blue-200 dark:border-blue-800 rounded-lg p-6 mb-6;
}

.master-entry-card {
  @apply bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-600 rounded-lg p-4 hover:shadow-md hover:border-blue-300 dark:hover:border-blue-600 transition-all duration-200 cursor-pointer;
}

.master-entry-card:hover {
  @apply transform -translate-y-0.5;
}

.master-entry-title {
  @apply font-semibold text-gray-900 dark:text-white text-sm mb-1;
}

.master-entry-subtitle {
  @apply text-gray-600 dark:text-gray-300 text-sm font-medium;
}

.add-from-master-btn {
  @apply bg-blue-100 dark:bg-blue-900/30 text-orange-500 dark:text-blue-300 border border-blue-300 dark:border-blue-600 rounded-lg p-2 hover:bg-blue-200 dark:hover:bg-blue-900/50 transition-colors;
}

.education-entry {
  @apply bg-gray-50 dark:bg-gray-800/50 border border-gray-200 dark:border-gray-700 rounded-lg p-6;
}

.form-grid {
  @apply grid grid-cols-1 md:grid-cols-2 gap-4;
}

.form-group {
  @apply space-y-1;
}

.form-label {
  @apply block text-sm font-medium text-gray-700 dark:text-gray-300;
}

.form-input {
  @apply w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-md shadow-sm focus:outline-none focus:ring-blue-500 focus:border-blue-500 dark:bg-gray-700 dark:text-white;
}

.form-textarea {
  @apply w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-md shadow-sm focus:outline-none focus:ring-blue-500 focus:border-blue-500 dark:bg-gray-700 dark:text-white resize-none;
}

.form-checkbox {
  @apply rounded border-gray-300 dark:border-gray-600 text-blue-600 shadow-sm focus:border-blue-300 focus:ring focus:ring-blue-200 focus:ring-opacity-50 dark:bg-gray-700;
}

.btn-secondary {
  @apply bg-white dark:bg-gray-700 text-gray-700 dark:text-gray-300 border border-gray-300 dark:border-gray-600 px-4 py-2 rounded-md font-medium hover:bg-gray-50 dark:hover:bg-gray-600 transition-colors;
}

.btn-secondary-sm {
  @apply bg-white dark:bg-gray-700 text-gray-700 dark:text-gray-300 border border-gray-300 dark:border-gray-600 px-3 py-1 rounded text-sm font-medium hover:bg-gray-50 dark:hover:bg-gray-600 transition-colors;
}
</style>