import { CV_CONFIG } from '../config/cvConfig.js'

/**
 * PDF Generation Service
 * Centralizes all PDF generation logic with consistent configuration
 */
export class PdfService {
  static async generateFromElement(element, filename, options = {}) {
    // Import html2pdf dynamically
    const html2pdf = (await import('html2pdf.js')).default
    
    // Clone and prepare element for PDF generation
    const clone = element.cloneNode(true)
    clone.style.transform = 'none'
    clone.style.transformOrigin = 'initial'
    
    // Merge options with defaults
    const pdfOptions = {
      margin: options.margin || CV_CONFIG.pdf.margin,
      filename: filename,
      image: { 
        type: 'jpeg', 
        quality: options.quality || CV_CONFIG.pdf.quality 
      },
      html2canvas: { 
        scale: options.scale || CV_CONFIG.pdf.scale,
        useCORS: true,
        letterRendering: true,
        allowTaint: false
      },
      jsPDF: { 
        unit: 'mm', 
        format: options.format || CV_CONFIG.pdf.format, 
        orientation: options.orientation || CV_CONFIG.pdf.orientation
      }
    }

    return await html2pdf().set(pdfOptions).from(clone).save()
  }

  static async generatePdfBlob(element, options = {}) {
    const html2pdf = (await import('html2pdf.js')).default
    
    const clone = element.cloneNode(true)
    clone.style.transform = 'none'
    clone.style.transformOrigin = 'initial'
    
    const pdfOptions = {
      margin: options.margin || CV_CONFIG.pdf.margin,
      image: { 
        type: 'jpeg', 
        quality: options.quality || CV_CONFIG.pdf.quality 
      },
      html2canvas: { 
        scale: options.scale || CV_CONFIG.pdf.scale,
        useCORS: true,
        letterRendering: true,
        allowTaint: false
      },
      jsPDF: { 
        unit: 'mm', 
        format: options.format || CV_CONFIG.pdf.format, 
        orientation: options.orientation || CV_CONFIG.pdf.orientation
      }
    }

    return await html2pdf().set(pdfOptions).from(clone).outputPdf('blob')
  }

  static generateFilename(userName, suffix = '') {
    const baseName = userName ? userName.replace(/[^a-zA-Z0-9]/g, '_') : 'CV'
    return suffix ? `${baseName}_${suffix}.pdf` : `${baseName}.pdf`
  }

  static async createTemporaryPreviewElement(getCvData) {
    // Create temporary container
    const tempContainer = document.createElement('div')
    tempContainer.style.position = 'absolute'
    tempContainer.style.left = '-9999px'
    tempContainer.style.top = '-9999px'
    tempContainer.style.width = CV_CONFIG.pdf.pageWidth
    tempContainer.style.background = 'white'
    tempContainer.style.visibility = 'hidden'
    document.body.appendChild(tempContainer)

    // Import and create ClientSidePreview component dynamically
    const { createApp } = await import('vue')
    const ClientSidePreview = (await import('../components/ClientSidePreview.vue')).default
    
    const app = createApp({
      components: { ClientSidePreview },
      template: '<ClientSidePreview :cv-data="cvData" />',
      data() {
        return {
          cvData: getCvData()
        }
      }
    })

    const mountedApp = app.mount(tempContainer)
    
    // Wait for component to render
    await new Promise(resolve => setTimeout(resolve, CV_CONFIG.ui.componentRenderDelay))
    
    // Get the preview element
    const previewElement = tempContainer.querySelector('.cv-preview')
    if (!previewElement) {
      // Cleanup on error
      document.body.removeChild(tempContainer)
      app.unmount()
      throw new Error('Could not create temporary preview element')
    }
    
    return {
      element: previewElement,
      cleanup: () => {
        document.body.removeChild(tempContainer)
        app.unmount()
      }
    }
  }
}