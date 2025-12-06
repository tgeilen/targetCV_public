<template>
  <section class="form-section">
    <h2 class="section-title">Personal Information</h2>
    
    <!-- Profile Selection for Authenticated Users -->
    <div v-if="isAuthenticated && masterPersonalInfo" class="master-data-section">
      <div class="flex items-center justify-between mb-3">
        <h3 class="text-sm font-medium text-gray-700 dark:text-gray-300">
          Use Your Profile Information
        </h3>
        <button 
          type="button"
          @click="$emit('use-master-data')"
          class="add-from-master-btn"
        >
          Use Saved Info
        </button>
      </div>
      <div class="master-entry-card">
        <div class="master-entry-title">{{ masterPersonalInfo.full_name || 'No name set' }}</div>
        <div class="master-entry-subtitle">
          {{ masterPersonalInfo.email || 'No email' }} • {{ masterPersonalInfo.location || 'No location' }}
        </div>
      </div>
    </div>

    <div class="form-grid">
      <div class="form-group">
        <label for="fullName" class="form-label">Full Name</label>
        <input
          id="fullName"
          type="text"
          :value="personalInfo.fullName"
          @input="updatePersonalInfo('fullName', $event.target.value)"
          class="form-input"
          placeholder="John Doe"
          required
        />
      </div>

      <div class="form-group">
        <label for="email" class="form-label">Email</label>
        <input
          id="email"
          type="email"
          :value="personalInfo.email"
          @input="updatePersonalInfo('email', $event.target.value)"
          class="form-input"
          placeholder="john.doe@example.com"
          required
        />
      </div>

      <div class="form-group">
        <label for="phone" class="form-label">Phone</label>
        <input
          id="phone"
          type="tel"
          :value="personalInfo.phone"
          @input="updatePersonalInfo('phone', $event.target.value)"
          class="form-input"
          placeholder="+1 (555) 123-4567"
        />
      </div>

      <div class="form-group">
        <label for="location" class="form-label">Location</label>
        <input
          id="location"
          type="text"
          :value="personalInfo.location"
          @input="updatePersonalInfo('location', $event.target.value)"
          class="form-input"
          placeholder="New York, NY"
        />
      </div>
    </div>
  </section>
</template>

<script>
export default {
  name: 'PersonalInfoFormEnhanced',
  props: {
    personalInfo: {
      type: Object,
      required: true
    },
    isAuthenticated: {
      type: Boolean,
      default: false
    },
    masterPersonalInfo: {
      type: Object,
      default: null
    }
  },
  emits: ['update:personal-info', 'use-master-data'],
  setup(props, { emit }) {
    const updatePersonalInfo = (field, value) => {
      const updated = { ...props.personalInfo, [field]: value }
      emit('update:personal-info', updated)
    }

    return {
      updatePersonalInfo
    }
  }
}
</script>