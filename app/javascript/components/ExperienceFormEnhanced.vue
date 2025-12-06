<template>
  <section class="form-section">
    <h2 class="section-title">Professional Experience</h2>
    
    <!-- Master Data Selection for Authenticated Users -->
    <div v-if="isAuthenticated && masterExperience.length > 0" class="master-data-section">
      <div class="flex items-center justify-between mb-4">
        <h3 class="text-sm font-medium text-gray-700 dark:text-gray-300">
          Add from Your Profile Experience ({{ filteredMasterExperience.length }}/{{ masterExperience.length }})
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
              placeholder="Search by company, job title, or location..."
              class="form-input text-sm"
            />
          </div>
          <div class="sm:w-48">
            <select v-model="filterIndustry" class="form-input text-sm">
              <option value="">All industries</option>
              <option value="Investment Banking">Investment Banking</option>
              <option value="Consulting">Consulting</option>
              <option value="Private Equity">Private Equity</option>
              <option value="Technology">Technology</option>
              <option value="Finance">Finance</option>
              <option value="Other">Other</option>
            </select>
          </div>
        </div>

        <!-- Master Experience Grid -->
        <div class="grid grid-cols-1 lg:grid-cols-2 gap-3 max-h-80 overflow-y-auto">
          <div 
            v-for="entry in filteredMasterExperience" 
            :key="entry.id"
            class="master-entry-card group"
            @click="addFromMaster(entry)"
          >
            <div class="flex items-start justify-between">
              <div class="flex-1 min-w-0">
                <div class="master-entry-title">
                  {{ entry.job_title }}
                </div>
                <div class="master-entry-subtitle">
                  {{ entry.company }}
                </div>
                <div class="text-xs text-gray-500 dark:text-gray-400 mt-1">
                  {{ entry.location }} • {{ formatDateRange(entry) }}
                </div>
                <div v-if="entry.industry" class="text-xs text-blue-600 dark:text-blue-400 mt-1">
                  {{ entry.industry }}
                </div>
                <div v-if="entry.base_bullet_points && entry.base_bullet_points.length > 0" 
                     class="text-xs text-gray-500 dark:text-gray-400 mt-2">
                  {{ entry.base_bullet_points.length }} responsibility{{ entry.base_bullet_points.length === 1 ? '' : 'ies' }}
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
        
        <div v-if="filteredMasterExperience.length === 0" class="text-center py-8 text-gray-500 dark:text-gray-400">
          No experience entries match your search criteria.
        </div>
      </div>
    </div>

    <!-- Current Experience Entries -->
    <div class="space-y-6">
      <div v-for="(experience, index) in experienceList" :key="index" class="experience-entry">
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-medium text-gray-800 dark:text-gray-200">
            Experience {{ index + 1 }}
            <span v-if="experience.masterId" class="text-sm text-blue-600 dark:text-blue-400 font-normal ml-2">
              (From saved entry)
            </span>
          </h3>
          <button
            v-if="experienceList.length > 1"
            type="button"
            @click="removeExperience(index)"
            class="text-red-600 hover:text-red-800 dark:text-red-400 dark:hover:text-red-300 text-sm font-medium"
          >
            Remove
          </button>
        </div>

        <div class="form-grid">
          <div class="form-group">
            <label :for="`job-title-${index}`" class="form-label">Job Title</label>
            <input
              :id="`job-title-${index}`"
              type="text"
              :value="experience.jobTitle"
              @input="updateExperience(index, 'jobTitle', $event.target.value)"
              class="form-input"
              placeholder="Investment Banking Analyst"
              required
            />
          </div>

          <div class="form-group">
            <label :for="`company-${index}`" class="form-label">Company</label>
            <input
              :id="`company-${index}`"
              type="text"
              :value="experience.company"
              @input="updateExperience(index, 'company', $event.target.value)"
              class="form-input"
              placeholder="Goldman Sachs"
              required
            />
          </div>

          <div class="form-group">
            <label :for="`exp-location-${index}`" class="form-label">Location</label>
            <input
              :id="`exp-location-${index}`"
              type="text"
              :value="experience.location"
              @input="updateExperience(index, 'location', $event.target.value)"
              class="form-input"
              placeholder="New York, NY"
            />
          </div>

          <div class="form-group">
            <label :for="`industry-${index}`" class="form-label">Industry (optional)</label>
            <select
              :id="`industry-${index}`"
              :value="experience.industry"
              @change="updateExperience(index, 'industry', $event.target.value)"
              class="form-input"
            >
              <option value="">Select industry</option>
              <option value="Investment Banking">Investment Banking</option>
              <option value="Consulting">Consulting</option>
              <option value="Private Equity">Private Equity</option>
              <option value="Technology">Technology</option>
              <option value="Finance">Finance</option>
              <option value="Other">Other</option>
            </select>
          </div>

          <div class="form-group">
            <label :for="`exp-start-month-${index}`" class="form-label">Start Date</label>
            <div class="flex space-x-2">
              <select
                :id="`exp-start-month-${index}`"
                :value="experience.startMonth"
                @change="updateExperience(index, 'startMonth', $event.target.value)"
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
                :value="experience.startYear"
                @input="updateExperience(index, 'startYear', $event.target.value)"
                class="form-input flex-1"
                placeholder="2022"
                min="1950"
                max="2030"
              />
            </div>
          </div>

          <div class="form-group">
            <label :for="`exp-end-date-${index}`" class="form-label">End Date</label>
            <div class="flex space-x-2">
              <select
                :value="experience.endMonth"
                @change="updateExperience(index, 'endMonth', $event.target.value)"
                class="form-input flex-1"
                :disabled="experience.isCurrent"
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
                :value="experience.endYear"
                @input="updateExperience(index, 'endYear', $event.target.value)"
                class="form-input flex-1"
                placeholder="2024"
                min="1950"
                max="2030"
                :disabled="experience.isCurrent"
              />
            </div>
            <div class="mt-2">
              <label class="inline-flex items-center">
                <input
                  type="checkbox"
                  :checked="experience.isCurrent"
                  @change="updateExperience(index, 'isCurrent', $event.target.checked)"
                  class="form-checkbox"
                />
                <span class="ml-2 text-sm text-gray-700 dark:text-gray-300">Currently employed here</span>
              </label>
            </div>
          </div>

          <div class="form-group col-span-2">
            <label :for="`company-description-${index}`" class="form-label">Company Description (optional)</label>
            <textarea
              :id="`company-description-${index}`"
              :value="experience.companyDescription"
              @input="updateExperience(index, 'companyDescription', $event.target.value)"
              class="form-textarea"
              placeholder="Brief description of the company and its business"
              rows="2"
            ></textarea>
          </div>
        </div>

        <!-- Bullet Points -->
        <div class="form-group mt-4">
          <label class="form-label">Key Responsibilities & Achievements</label>
          <div v-for="(point, pointIndex) in experience.bulletPoints" :key="pointIndex" class="flex items-start space-x-2 mb-2">
            <textarea
              :value="point"
              @input="updateBulletPoint(index, pointIndex, $event.target.value)"
              class="form-textarea flex-1"
              placeholder="Executed M&A transactions worth $2B+ across TMT sector, leading financial modeling and due diligence"
              rows="2"
            ></textarea>
            <button
              v-if="experience.bulletPoints.length > 1"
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
            Add Responsibility
          </div>
      </div>
    </div>

    <!-- Add Experience Button -->
    <div class="flex justify-center mt-6">
      <button
        type="button"
        @click="addExperience"
        class="btn-secondary"
      >
        Add Another Experience
      </button>
    </div>
  </section>
</template>

<script>
import { ref, computed } from 'vue'

export default {
  name: 'ExperienceFormEnhanced',
  props: {
    experienceList: {
      type: Array,
      required: true
    },
    isAuthenticated: {
      type: Boolean,
      default: false
    },
    masterExperience: {
      type: Array,
      default: () => []
    }
  },
  emits: ['update:experience-list', 'add-from-master'],
  setup(props, { emit }) {
    const showMasterData = ref(true)
    const searchQuery = ref('')
    const filterIndustry = ref('')

    const filteredMasterExperience = computed(() => {
      let filtered = props.masterExperience

      // Apply search filter
      if (searchQuery.value) {
        const query = searchQuery.value.toLowerCase()
        filtered = filtered.filter(entry => 
          (entry.company?.toLowerCase().includes(query)) ||
          (entry.job_title?.toLowerCase().includes(query)) ||
          (entry.location?.toLowerCase().includes(query)) ||
          (entry.industry?.toLowerCase().includes(query))
        )
      }

      // Apply industry filter
      if (filterIndustry.value) {
        filtered = filtered.filter(entry => entry.industry === filterIndustry.value)
      }

      return filtered
    })

    const updateExperience = (index, field, value) => {
      const updated = [...props.experienceList]
      updated[index] = { ...updated[index], [field]: value }
      
      // Clear end date if currently employed
      if (field === 'isCurrent' && value) {
        updated[index].endMonth = ''
        updated[index].endYear = ''
      }
      
      emit('update:experience-list', updated)
    }

    const updateBulletPoint = (expIndex, pointIndex, value) => {
      const updated = [...props.experienceList]
      updated[expIndex].bulletPoints[pointIndex] = value
      emit('update:experience-list', updated)
    }

    const addBulletPoint = (index) => {
      const updated = [...props.experienceList]
      updated[index].bulletPoints.push('')
      emit('update:experience-list', updated)
    }

    const removeBulletPoint = (expIndex, pointIndex) => {
      const updated = [...props.experienceList]
      updated[expIndex].bulletPoints.splice(pointIndex, 1)
      emit('update:experience-list', updated)
    }

    const addExperience = () => {
      const newExperience = {
        jobTitle: '',
        company: '',
        startMonth: '',
        startYear: '',
        endMonth: '',
        endYear: '',
        location: '',
        industry: '',
        companyDescription: '',
        bulletPoints: [''],
        isCurrent: false
      }
      emit('update:experience-list', [...props.experienceList, newExperience])
    }

    const removeExperience = (index) => {
      const updated = [...props.experienceList]
      updated.splice(index, 1)
      emit('update:experience-list', updated)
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
      filterIndustry,
      filteredMasterExperience,
      updateExperience,
      updateBulletPoint,
      addBulletPoint,
      removeBulletPoint,
      addExperience,
      removeExperience,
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

.experience-entry {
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