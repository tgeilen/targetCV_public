import { ref } from 'vue'
import html2pdf from 'html2pdf.js'

export function usePdfGeneration() {
  const isPdfGenerating = ref(false)

  const generateCV = async (previewContainer, personalInfo) => {
    try {
      // Ensure we have a preview to work with
      if (!previewContainer.value) {
        alert('Please wait for the preview to load before generating PDF.')
        return
      }

      isPdfGenerating.value = true

      // Get the user's name for the filename
      const userName = personalInfo.fullName || 'CV'
      const filename = `CV_${userName.replace(/[^a-zA-Z0-9]/g, '_')}.pdf`

      // Create a clone of the preview container for PDF generation
      const element = previewContainer.value.$el || previewContainer.value
      const clone = element.cloneNode(true)
      
      // Remove any zoom scaling for PDF generation
      clone.style.transform = 'none'
      clone.style.transformOrigin = 'initial'
      
      // Configure html2pdf options - simplified for reliability
      const opt = {
        margin: [10, 10, 10, 10], // Top, right, bottom, left (in mm)
        filename: filename,
        image: { 
          type: 'jpeg', 
          quality: 0.95 
        },
        html2canvas: { 
          scale: 3, // Higher quality for crisp text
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

      // Generate and download the PDF
      console.log('🎯 Generating PDF from preview...')
      await html2pdf().set(opt).from(clone).save()
      console.log('✅ PDF generated successfully!')

    } catch (error) {
      console.error('❌ Error generating PDF:', error)
      alert('Error generating PDF. Please check the console for details.')
    } finally {
      isPdfGenerating.value = false
    }
  }

  return {
    isPdfGenerating,
    generateCV
  }
}