import { ref } from 'vue'

export function useAuth() {
  const isAuthenticated = ref(false)
  const currentUser = ref(null)

  // Check authentication status
  const checkAuthStatus = async () => {
    try {
      const response = await fetch('/api/users/current', {
        headers: {
          'Accept': 'application/json'
        }
      })
      
      if (response.ok) {
        const data = await response.json()
        if (data.success) {
          isAuthenticated.value = true
          currentUser.value = data.user
        } else {
          isAuthenticated.value = false
          currentUser.value = null
        }
      } else if (response.status === 401) {
        // 401 is expected for non-authenticated users - don't log as error
        isAuthenticated.value = false
        currentUser.value = null
      } else {
        // Other HTTP errors should be logged
        console.error('Auth check failed with status:', response.status)
        isAuthenticated.value = false
        currentUser.value = null
      }
    } catch (error) {
      // Only log network errors, not authentication failures
      console.error('Network error checking auth status:', error)
      isAuthenticated.value = false
      currentUser.value = null
    }
  }

  // Handle logout
  const handleLogout = async () => {
    try {
      const response = await fetch('/api/users/signout', {
        method: 'DELETE',
        headers: {
          'Accept': 'application/json',
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]')?.getAttribute('content') || ''
        }
      })

      if (response.ok) {
        isAuthenticated.value = false
        currentUser.value = null
        // Redirect to home page
        window.location.href = '/'
      } else {
        console.error('Logout failed')
      }
    } catch (error) {
      console.error('Error during logout:', error)
    }
  }

  return {
    isAuthenticated,
    currentUser,
    checkAuthStatus,
    handleLogout
  }
}