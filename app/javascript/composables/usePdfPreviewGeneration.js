import { ref, createApp } from 'vue'
import html2pdf from 'html2pdf.js'
import PDFObject from 'pdfobject'
import ClientSidePreview from '../components/ClientSidePreview.vue'

export function usePdfPreviewGeneration() {
  const isPdfGenerating = ref(false)
  const pdfError = ref(null)

  const generatePdfPreview = async (cvData) => {
    try {
      isPdfGenerating.value = true
      pdfError.value = null

      console.log('🎯 Generating PDF preview from CV data...')

      // Create a temporary container for rendering the ClientSidePreview component
      const tempContainer = document.createElement('div')
      tempContainer.style.cssText = `
        position: absolute;
        left: -9999px;
        top: -9999px;
        width: 8.5in;
        visibility: hidden;
        background: white;
        font-family: 'Georgia', serif;
      `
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
      console.log('🎨 Vue component mounted for PDF preview generation')

      // Wait for Vue component to fully render
      await new Promise(resolve => setTimeout(resolve, 200))

      // Get the rendered component element
      const previewElement = tempContainer.querySelector('.cv-preview')
      if (!previewElement) {
        throw new Error('Preview element not found - component may not have rendered properly')
      }

      // Create a clone for PDF generation (same as download process)
      const clone = previewElement.cloneNode(true)
      clone.style.transform = 'none'
      clone.style.transformOrigin = 'initial'

      // Configure html2pdf options - EXACTLY the same as download to ensure consistency
      const opt = {
        margin: [10, 10, 10, 10], // Top, right, bottom, left (in mm)
        filename: 'preview.pdf', // Not used for blob generation
        image: { 
          type: 'jpeg', 
          quality: 0.95 
        },
        html2canvas: { 
          scale: 3, // Same as download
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

      // Generate PDF as blob
      console.log('🔄 Converting to PDF blob...')
      const pdfBlob = await html2pdf().set(opt).from(clone).outputPdf('blob')
      
      // Create object URL for the PDF blob
      console.log('🖼️ Creating PDF preview with PDFObject...')
      const pdfUrl = URL.createObjectURL(pdfBlob)
      
      // Return the PDF URL instead of images - PDFObject will handle the display
      const previewData = {
        type: 'pdf',
        url: pdfUrl,
        blob: pdfBlob,
        // Calculate approximate page count based on content height
        pageCount: await estimatePageCount(clone)
      }
      
      // Cleanup
      document.body.removeChild(tempContainer)
      app.unmount()

      console.log('✅ PDF preview generated successfully!')
      return previewData

    } catch (error) {
      console.error('❌ Error generating PDF preview:', error)
      pdfError.value = `PDF preview failed: ${error.message}`
      return null
    } finally {
      isPdfGenerating.value = false
    }
  }

  // Estimate page count based on content height (for UI feedback)
  const estimatePageCount = async (element) => {
    try {
      const contentHeight = element.scrollHeight
      const pageHeight = 1122 // Approximate A4 height in pixels at 96 DPI
      const estimatedPages = Math.ceil(contentHeight / pageHeight)
      console.log(`📐 Estimated pages: ${estimatedPages} (content height: ${contentHeight}px)`)
      return estimatedPages
    } catch (error) {
      console.warn('Could not estimate page count:', error)
      return 1
    }
  }

  // Embed PDF using PDFObject into a container
  const embedPdfIntoContainer = (containerElement, pdfUrl, options = {}) => {
    try {
      console.log('📄 Embedding PDF with PDFObject...')
      
      // Clear the container
      containerElement.innerHTML = ''
      
      // Set up PDFObject options with oversized dimensions and centering
      const pdfOptions = {
        height: "102%", // Slightly larger to hide borders
        width: "102%",  // Slightly larger to hide borders
        page: "1",
        pdfOpenParams: {
          view: "FitH",
          pagemode: "none",
          toolbar: "0",
          statusbar: "0",
          messages: "0",
          navpanes: "0",
          scrollbar: "1"
        },
        fallbackLink: false,
        PDFJS_URL: false, // Use browser's native PDF viewer
        ...options
      }
      
      // Use PDFObject to embed the PDF
      const success = PDFObject.embed(pdfUrl, containerElement, pdfOptions)
      
      if (success) {
        console.log('✅ PDF embedded successfully with PDFObject')
        
        // Wait a moment for the PDF to fully load, then apply centering and sizing
        setTimeout(() => {
          const embedElement = containerElement.querySelector('embed, object, iframe')
          if (embedElement) {
            // Apply 102% sizing and centering to hide the native borders
            embedElement.style.cssText += `
              width: 104% !important;
              height: 104% !important;
              position: absolute !important;
              top: 50% !important;
              left: 50% !important;
              transform: translate(-50%, -50%) !important;
              border: none !important;
              outline: none !important;
              margin: 0 !important;
              padding: 0 !important;
              background: white !important;
              z-index: 1 !important; /* Added z-index for layering */
            `
          }
        }, 100) // Small delay to ensure PDF is loaded
        
        // Style the container to enable absolute positioning and hide overflow
        containerElement.style.cssText += `
          position: relative !important;
          background: white !important;
          border: none !important;
          outline: none !important;
          box-shadow: none !important;
          overflow: hidden !important;
          border-radius: 14px !important;
        `
        
        return true
      } else {
        console.warn('⚠️ PDFObject embedding failed, likely no PDF plugin available')
        
        // Fallback: show a message with download link
        containerElement.innerHTML = `
          <div style="
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            height: 100%;
            background: white;
            color: #6c757d;
            text-align: center;
            padding: 40px;
            border-radius: 8px;
            border: 1px solid #e9ecef;
          ">
            <div style="font-size: 48px; margin-bottom: 20px;">📄</div>
            <h3 style="margin: 0 0 16px 0; color: #495057;">PDF Preview</h3>
            <p style="margin: 0 0 20px 0;">Your browser doesn't support inline PDF display.</p>
            <a href="${pdfUrl}" target="_blank" style="
              display: inline-flex;
              align-items: center;
              padding: 12px 24px;
              background: #667eea;
              color: white;
              text-decoration: none;
              border-radius: 6px;
              font-weight: 500;
            ">
              <svg style="width: 16px; height: 16px; margin-right: 8px;" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 6H6a2 2 0 00-2 2v10a2 2 0 002 2h10a2 2 0 002-2v-4M14 4h6m0 0v6m0-6L10 14"></path>
              </svg>
              Open PDF in New Tab
            </a>
          </div>
        `
        return false
      }
    } catch (error) {
      console.error('❌ Error embedding PDF:', error)
      
      // Error fallback
      containerElement.innerHTML = `
        <div style="
          display: flex;
          flex-direction: column;
          align-items: center;
          justify-content: center;
          height: 100%;
          background: white;
          color: #c53030;
          text-align: center;
          padding: 40px;
          border-radius: 8px;
          border: 1px solid #e9ecef;
        ">
          <div style="font-size: 48px; margin-bottom: 20px;">⚠️</div>
          <h3 style="margin: 0 0 16px 0;">PDF Preview Error</h3>
          <p style="margin: 0;">${error.message}</p>
        </div>
      `
      return false
    }
  }

  // Clean up PDF URL when no longer needed
  const cleanupPdfUrl = (url) => {
    if (url && url.startsWith('blob:')) {
      URL.revokeObjectURL(url)
      console.log('🧹 PDF URL cleaned up')
    }
  }

  return {
    isPdfGenerating,
    pdfError,
    generatePdfPreview,
    embedPdfIntoContainer,
    cleanupPdfUrl
  }
}