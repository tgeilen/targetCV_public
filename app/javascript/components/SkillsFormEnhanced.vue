<template>
  <section class="form-section">
    <div class="section-header">
      <h2 class="section-title text-orange-500 font-bold">Skills & Interests</h2>
      <ContextMenu
        :is-authenticated="isAuthenticated"
        add-new-label="Add New Category"
        add-from-master-label="Add from Profile"
        @add-new="addCategory"
        @add-from-master="handleAddFromMaster"
      />
    </div>
    
    <!-- Skills Categories -->
    <div class="space-y-6">
      <div v-for="(category, categoryIndex) in skillCategories" :key="categoryIndex" class="skill-category">
        <div class="flex items-start sm:items-center justify-between mb-4 flex-col sm:flex-row space-y-2 sm:space-y-0">
          <h3 class="text-lg font-medium text-gray-800 dark:text-gray-200">
            Skill Category {{ categoryIndex + 1 }}
          </h3>
          <button
            v-if="skillCategories.length > 1"
            type="button"
            @click="removeCategory(categoryIndex)"
            class="text-red-600 hover:text-red-800 dark:text-red-400 dark:hover:text-red-300 text-sm font-medium self-start sm:self-center"
          >
            Remove Category
          </button>
        </div>

        <div class="form-group mb-4">
          <label :for="`category-name-${categoryIndex}`" class="form-label">Category Name</label>
          <input
            :id="`category-name-${categoryIndex}`"
            type="text"
            :value="category.name"
            @input="updateCategoryName(categoryIndex, $event.target.value)"
            class="form-input"
            placeholder="Programming Languages, Software Tools, etc."
            required
          />
        </div>

        <!-- Skills in this category -->
        <div class="space-y-3">
          <div 
            v-for="(skill, skillIndex) in category.skills" 
            :key="skillIndex"
            class="skill-entry"
          >
            <div class="flex items-start space-x-2 sm:space-x-3">
              <div class="flex-1 grid grid-cols-1 gap-3">
                <div>
                  <label class="form-label text-xs">Skill Name</label>
                  <input
                    type="text"
                    :value="skill.name"
                    @input="updateSkill(categoryIndex, skillIndex, 'name', $event.target.value)"
                    class="form-input"
                    placeholder="Python, Excel, Financial Modeling, etc."
                    required
                  />
                </div>
                <div>
                  <label class="form-label text-xs">Proficiency Level</label>
                  <select
                    :value="skill.level"
                    @change="updateSkill(categoryIndex, skillIndex, 'level', $event.target.value)"
                    class="form-input"
                  >
                    <option value="">Select level</option>
                    <option value="Beginner">Beginner</option>
                    <option value="Intermediate">Intermediate</option>
                    <option value="Advanced">Advanced</option>
                    <option value="Expert">Expert</option>
                  </select>
                </div>
              </div>
              <button
                v-if="category.skills.length > 1"
                type="button"
                @click="removeSkill(categoryIndex, skillIndex)"
                class="text-red-600 hover:text-red-800 dark:text-red-400 dark:hover:text-red-300 mt-6 flex-shrink-0"
                title="Remove skill"
              >
                <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
                </svg>
              </button>
            </div>
          </div>
        </div>

        <button
          type="button"
          @click="addSkill(categoryIndex)"
          class="btn-secondary-sm mt-3"
        >
          Add Skill to Category
        </button>
      </div>
    </div>

    <!-- Master Data Modal -->
    <MasterDataModal 
      :is-open="showMasterDataModal"
      data-type="skills"
      @close="closeMasterDataModal"
      @items-selected="handleMasterDataSelection"
    />
  </section>
</template>

<script>
import { ref, computed } from 'vue'

export default {
  name: 'SkillsFormEnhanced',
  props: {
    skillCategories: {
      type: Array,
      required: true
    },
    isAuthenticated: {
      type: Boolean,
      default: false
    },
    masterSkills: {
      type: Array,
      default: () => []
    }
  },
  emits: ['update:skill-categories', 'add-from-master'],
  setup(props, { emit }) {
    const showMasterDataModal = ref(false)
    const searchQuery = ref('')
    const filterProficiency = ref('')

    const filteredMasterSkills = computed(() => {
      let filtered = props.masterSkills

      // Apply search filter
      if (searchQuery.value) {
        const query = searchQuery.value.toLowerCase()
        filtered = filtered.filter(skill => 
          (skill.skill_name?.toLowerCase().includes(query)) ||
          (skill.category?.toLowerCase().includes(query)) ||
          (skill.proficiency_level?.toLowerCase().includes(query))
        )
      }

      // Apply proficiency filter
      if (filterProficiency.value) {
        filtered = filtered.filter(skill => skill.proficiency_level === filterProficiency.value)
      }

      return filtered
    })

    const updateCategoryName = (categoryIndex, name) => {
      const updated = [...props.skillCategories]
      updated[categoryIndex] = { ...updated[categoryIndex], name }
      emit('update:skill-categories', updated)
    }

    const updateSkill = (categoryIndex, skillIndex, field, value) => {
      const updated = [...props.skillCategories]
      updated[categoryIndex].skills[skillIndex] = {
        ...updated[categoryIndex].skills[skillIndex],
        [field]: value
      }
      emit('update:skill-categories', updated)
    }

    const addSkill = (categoryIndex) => {
      const updated = [...props.skillCategories]
      updated[categoryIndex].skills.push({ name: '', level: '' })
      emit('update:skill-categories', updated)
    }

    const removeSkill = (categoryIndex, skillIndex) => {
      const updated = [...props.skillCategories]
      updated[categoryIndex].skills.splice(skillIndex, 1)
      emit('update:skill-categories', updated)
    }

    const addCategory = () => {
      const newCategory = {
        name: '',
        skills: [{ name: '', level: '' }]
      }
      emit('update:skill-categories', [...props.skillCategories, newCategory])
    }

    const removeCategory = (categoryIndex) => {
      const updated = [...props.skillCategories]
      updated.splice(categoryIndex, 1)
      emit('update:skill-categories', updated)
    }

    const handleAddFromMaster = (masterSkill) => {
      emit('add-from-master', masterSkill)
      closeMasterDataModal()
    }

    const closeMasterDataModal = () => {
      showMasterDataModal.value = false
    }

    return {
      showMasterDataModal,
      searchQuery,
      filterProficiency,
      filteredMasterSkills,
      updateCategoryName,
      updateSkill,
      addSkill,
      removeSkill,
      addCategory,
      removeCategory,
      handleAddFromMaster,
      closeMasterDataModal
    }
  }
}
</script>

<style scoped>
.master-data-section {
  @apply bg-gradient-to-r from-blue-50 to-indigo-50 dark:from-blue-900/20 dark:to-indigo-900/20 border border-blue-200 dark:border-blue-800 rounded-lg p-6 mb-6;
}

.master-skill-tag {
  @apply bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-600 
         rounded-lg p-3 cursor-pointer hover:shadow-md hover:border-blue-300 dark:hover:border-blue-600 
         transition-all duration-200;
}

.master-skill-tag:hover {
  @apply transform -translate-y-0.5;
}

.add-from-master-btn-small {
  @apply bg-blue-100 dark:bg-blue-900/30 text-orange-500 dark:text-blue-300 border border-blue-300 dark:border-blue-600 rounded p-1 hover:bg-blue-200 dark:hover:bg-blue-900/50 transition-colors;
}

.skill-category {
  @apply bg-gray-50 dark:bg-gray-800/50 border border-gray-200 dark:border-gray-700 rounded-lg p-6;
}

.skill-entry {
  @apply bg-white dark:bg-gray-700 border border-gray-200 dark:border-gray-600 rounded-lg p-4;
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

.btn-secondary {
  @apply bg-white dark:bg-gray-700 text-gray-700 dark:text-gray-300 border border-gray-300 dark:border-gray-600 px-4 py-2 rounded-md font-medium hover:bg-gray-50 dark:hover:bg-gray-600 transition-colors;
}

.btn-secondary-sm {
  @apply bg-white dark:bg-gray-700 text-gray-700 dark:text-gray-300 border border-gray-300 dark:border-gray-600 px-3 py-1 rounded text-sm font-medium hover:bg-gray-50 dark:hover:bg-gray-600 transition-colors;
}
</style>