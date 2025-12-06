import { ref, createApp } from 'vue'
import html2pdf from 'html2pdf.js'
import ClientSidePreview from '../components/ClientSidePreview.vue'

export function useCvDirectDownload() {
  const isDownloading = ref(false)
  const downloadError = ref(null)

  // Get CSRF token
  const getCSRFToken = () => {
    const meta = document.querySelector('meta[name="csrf-token"]')
    return meta ? meta.getAttribute('content') : ''
  }

  // Transform backend CV data to frontend format (reused from useCvLoader)
  const transformBackendDataToFrontend = (cvData) => {
    return {
      personalInfo: {
        fullName: cvData.personal_info?.full_name || '',
        email: cvData.personal_info?.email || '',
        phone: cvData.personal_info?.phone || '',
        location: cvData.personal_info?.location || ''
      },
      educationList: cvData.education_entries?.map(edu => ({
        institution: edu.institution || '',
        location: edu.location || '',
        startMonth: edu.start_month?.toString() || '',
        startYear: edu.start_year?.toString() || '',
        endMonth: edu.end_month?.toString() || '',
        endYear: edu.end_year?.toString() || '',
        programName: edu.program_name || '',
        programType: edu.program_type || '',
        gpa: edu.gpa || '',
        bulletPoints: edu.bullet_points || [''],
        isCurrent: edu.is_current || false
      })) || [],
      experienceList: cvData.experience_entries?.map(exp => ({
        jobTitle: exp.job_title || '',
        company: exp.company || '',
        startMonth: exp.start_month?.toString() || '',
        startYear: exp.start_year?.toString() || '',
        endMonth: exp.end_month?.toString() || '',
        endYear: exp.end_year?.toString() || '',
        location: exp.location || '',
        companyDescription: exp.company_description || '',
        bulletPoints: exp.bullet_points || [''],
        isCurrent: exp.is_current || false
      })) || [],
      activitiesList: cvData.activity_entries?.map(act => ({
        organization: act.organization || '',
        role: act.role || '',
        startMonth: act.start_month?.toString() || '',
        startYear: act.start_year?.toString() || '',
        endMonth: act.end_month?.toString() || '',
        endYear: act.end_year?.toString() || '',
        bulletPoints: act.bullet_points || [''],
        isCurrent: act.is_current || false
      })) || []
    }
  }

  // Main download function
  const downloadCvDirectly = async (cvId) => {
    if (!cvId) {
      downloadError.value = 'CV ID is required'
      return { success: false, error: 'CV ID is required' }
    }

    isDownloading.value = true
    downloadError.value = null

    try {
      console.log('📡 Fetching CV data for direct download:', cvId)

      // 1. Fetch CV data from backend
      const response = await fetch(`/api/cvs/${cvId}`, {
        method: 'GET',
        headers: {
          'Accept': 'application/json',
          'X-CSRF-Token': getCSRFToken()
        }
      })

      if (!response.ok) {
        throw new Error(`Failed to load CV: ${response.status}`)
      }

      const data = await response.json()
      
      if (!data.success) {
        throw new Error(data.message || 'Failed to load CV data')
      }

      // 2. Transform data to frontend format
      const cvData = transformBackendDataToFrontend(data.cv)
      console.log('🔄 Transformed CV data:', cvData)

      // 3. Create a temporary Vue component instance for PDF generation
      const tempContainer = document.createElement('div')
      tempContainer.style.position = 'absolute'
      tempContainer.style.left = '-9999px'
      tempContainer.style.top = '-9999px'
      tempContainer.style.width = '210mm' // A4 width
      tempContainer.style.minHeight = '297mm' // A4 height
      tempContainer.style.background = 'white'
      tempContainer.style.zIndex = '-1'
      document.body.appendChild(tempContainer)

      // Create Vue app instance with ClientSidePreview component
      const app = createApp({
        components: {
          ClientSidePreview
        },
        template: '<ClientSidePreview :cv-data="cvData" />',
        data() {
          return {
            cvData: cvData
          }
        }
      })

      // Mount the component
      const mountedApp = app.mount(tempContainer)
      console.log('🎨 Vue component mounted for PDF generation')

      // 4. Wait for Vue component to fully render
      await new Promise(resolve => setTimeout(resolve, 200))

      // 5. Get the rendered component element (same approach as CvCreatorWithPreview)
      const previewElement = tempContainer.querySelector('.cv-preview')
      if (!previewElement) {
        throw new Error('Preview element not found - component may not have rendered properly')
      }

      // 6. Create a clone for PDF generation (same as working version)
      const clone = previewElement.cloneNode(true)
      clone.style.transform = 'none'
      clone.style.transformOrigin = 'initial'

      // 7. Generate PDF with the same settings as CvCreatorWithPreview
      const fileName = `CV_${(cvData.personalInfo.fullName || 'Untitled').replace(/[^a-zA-Z0-9]/g, '_')}.pdf`
      
      const opt = {
        margin: [10, 10, 10, 10],
        filename: fileName,
        image: { 
          type: 'jpeg', 
          quality: 0.95 
        },
        html2canvas: { 
          scale: 3,
          useCORS: true,
          letterRendering: true,
          allowTaint: false
        },
        jsPDF: { 
          unit: 'mm', 
          format: 'A4', 
          orientation: 'portrait'
        }
      }

      console.log('📄 Generating PDF blob from Vue component...')
      const pdfBlob = await html2pdf().set(opt).from(clone).outputPdf('blob')
      
      // Create object URL for the blob
      const pdfUrl = URL.createObjectURL(pdfBlob)
      
      // Download the PDF
      const downloadLink = document.createElement('a')
      downloadLink.href = pdfUrl
      downloadLink.download = fileName
      document.body.appendChild(downloadLink)
      downloadLink.click()
      document.body.removeChild(downloadLink)
      
      // Open PDF in new tab
      const newTab = window.open(pdfUrl, '_blank')
      if (!newTab) {
        console.warn('Pop-up blocked. PDF downloaded but could not open in new tab.')
      }
      
      // Clean up the object URL after a delay to ensure download completes
      setTimeout(() => {
        URL.revokeObjectURL(pdfUrl)
      }, 1000)

      console.log('✅ PDF generated, downloaded, and opened in new tab successfully!')

      // 8. Cleanup - unmount Vue app and remove container
      app.unmount()
      document.body.removeChild(tempContainer)

      return { success: true, filename: fileName }

    } catch (error) {
      console.error('❌ Error during direct CV download:', error)
      downloadError.value = error.message
      return { success: false, error: error.message }
    } finally {
      isDownloading.value = false
    }
  }

  return {
    isDownloading,
    downloadError,
    downloadCvDirectly
  }
}