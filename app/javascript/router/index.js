import { createRouter, createWebHistory } from 'vue-router'

// Import components
import App from '../App.vue'
import CvCreatorWithPreview from '../CvCreatorWithPreview.vue'
import Login from '../components/Login.vue'
import Signup from '../components/Signup.vue'
import UserProfile from '../components/UserProfile.vue'
import Dashboard from '../components/Dashboard.vue'
import CvCreationWizard from '../components/CvCreationWizard.vue'

const routes = [
  {
    path: '/',
    name: 'Home',
    component: App
  },
  {
    path: '/dashboard',
    name: 'Dashboard',
    component: Dashboard,
    meta: { requiresAuth: true }
  },
  {
    path: '/cv-creator',
    name: 'CvCreator',
    component: CvCreatorWithPreview
  },
  {
    path: '/cv-creator/:id',
    name: 'CvEdit',
    component: CvCreatorWithPreview,
    props: route => ({ cvId: route.params.id })
  },
  // Legacy route for backwards compatibility
  {
    path: '/cv/create',
    name: 'CvCreate',
    redirect: '/cv-creator'
  },
  {
    path: '/login',
    name: 'Login',
    component: Login
  },
  {
    path: '/signup',
    name: 'Signup',
    component: Signup
  },
  {
    path: '/profile',
    name: 'Profile',
    component: UserProfile,
    meta: { requiresAuth: true }
  },
  {
    path: '/password/new',
    name: 'ForgotPassword',
    component: () => import('../components/ForgotPassword.vue') // Lazy load
  },
  {
    path: '/password/edit',
    name: 'PasswordReset',
    component: () => import('../components/PasswordReset.vue') // Lazy load
  },
  {
    path: '/users/confirmation',
    name: 'EmailConfirmation',
    component: () => import('../components/SimpleEmailConfirmation.vue') // Updated to use the new simple version
  },
  {
    path: '/cv-creation-wizard',
    name: 'CvCreationWizard',
    component: CvCreationWizard,
    meta: { requiresAuth: true }
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

// Navigation guard for protected routes and landing page redirection
router.beforeEach(async (to) => {
  // Check if user is authenticated for any route that might need it
  let isAuthenticated = false
  let authCheckResponse = null
  
  try {
    const response = await fetch('/api/users/current', {
      headers: { 'Accept': 'application/json' }
    })
    authCheckResponse = await response.json()
    isAuthenticated = response.ok && authCheckResponse.success
  } catch (error) {
    console.error('Error checking auth status in router:', error)
    isAuthenticated = false
  }

  // Redirect authenticated users from landing page to dashboard
  if (to.name === 'Home' && isAuthenticated) {
    return { name: 'Dashboard' }
  }

  // Handle protected routes
  if (to.meta.requiresAuth) {
    if (!isAuthenticated) {
      return { name: 'Login', query: { redirect: to.fullPath } }
    }
  }
})

export default router