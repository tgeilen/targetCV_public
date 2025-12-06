// Composable for combining CV PDF with references PDF
import { ref } from 'vue'
import { PDFDocument } from 'pdf-lib'
import { ApiService } from '../services/ApiService.js'
import { PdfService } from '../services/PdfService.js'
import { CV_CONFIG } from '../config/cvConfig.js'

// Create global reactive refs that can be accessed from any component
export const GLOBAL_hasReferences = ref(false)
export const GLOBAL_referencesInfo = ref(null)

export function useCvWithReferences() {
  const isCheckingReferences = ref(false)
  const isGeneratingWithReferences = ref(false)
  const referencesError = ref('')

  /**
   * Set reference document state directly without going to the server
   */
  const setReferenceState = (hasRefs, info = null) => {
    console.log('📌 Directly setting reference state:', { hasRefs, info })
    GLOBAL_hasReferences.value = hasRefs
    if (info) {
      GLOBAL_referencesInfo.value = info
    }
  }

  /**
   * Check if a CV has references and get reference info - now using ApiService
   */
  const checkCvReferences = async (cvId) => {
    if (!cvId) return { hasReferences: GLOBAL_hasReferences.value, referencesInfo: GLOBAL_referencesInfo.value }

    isCheckingReferences.value = true
    referencesError.value = ''

    try {
      const data = await ApiService.checkReferences(cvId)
      
      // Update the global state
      GLOBAL_hasReferences.value = data.has_references
      GLOBAL_referencesInfo.value = data.references_info || null
      
      return {
        hasReferences: GLOBAL_hasReferences.value,
        referencesInfo: GLOBAL_referencesInfo.value
      }
    } catch (error) {
      console.error('Error checking CV references:', error)
      referencesError.value = 'Failed to check references'
      return { hasReferences: GLOBAL_hasReferences.value, referencesInfo: GLOBAL_referencesInfo.value }
    } finally {
      isCheckingReferences.value = false
    }
  }

  /**
   * Generate CV with references - combines CV PDF with references PDF
   * Now using PdfService for consistent PDF generation
   */
  const generateCvWithReferences = async (cvData, previewElement, cvId, filename = null) => {
    isGeneratingWithReferences.value = true
    referencesError.value = ''

    try {
      // Step 1: Generate CV PDF using PdfService
      const element = previewElement.$el || previewElement
      const cvPdfArrayBuffer = await PdfService.generatePdfBlob(element)
      
      // Convert blob to ArrayBuffer
      const cvArrayBuffer = await cvPdfArrayBuffer.arrayBuffer()
      
      // Step 2: Fetch references PDF from backend
      const referencesPdfArrayBuffer = await fetchReferencesPdf(cvId)
      
      // Step 3: Combine both PDFs
      const combinedPdfBytes = await combinePdfs(cvArrayBuffer, referencesPdfArrayBuffer)
      
      // Step 4: Download the combined PDF
      const userName = cvData.personalInfo?.fullName || 'CV'
      const finalFilename = filename || PdfService.generateFilename(userName, 'with_References')
      
      downloadPdfBlob(combinedPdfBytes, finalFilename)
      
      return { success: true, filename: finalFilename }
    } catch (error) {
      console.error('Error generating CV with references:', error)
      referencesError.value = error.message || 'Failed to generate CV with references'
      return { success: false, error: error.message }
    } finally {
      isGeneratingWithReferences.value = false
    }
  }

  /**
   * Fetch references PDF from backend
   */
  const fetchReferencesPdf = async (cvId) => {
    try {
      console.log(`🔄 Fetching references for CV ID: ${cvId}...`)
      
      const response = await fetch(`${CV_CONFIG.api.cvs}/${cvId}/references`, {
        method: 'GET',
        headers: {
          'Accept': 'application/json',
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]')?.getAttribute('content') || ''
        }
      })

      if (!response.ok) {
        throw new Error(`Failed to fetch references metadata: ${response.statusText}`)
      }
      
      const data = await response.json()
      
      // If no references found or empty array, return null (handled by combinePdfs)
      if (!data.has_references || !data.entries_with_references || data.entries_with_references.length === 0) {
        console.warn('⚠️ No reference documents found')
        return null
      }
      
      console.log(`📄 Found ${data.entries_with_references.length} entries with references`)
      
      // Create a single PDF from all reference documents
      const combinedReferencesDoc = await PDFDocument.create()
      
      // Loop through each entry with references
      for (const entry of data.entries_with_references) {
        try {
          // Map entry type from the data (ensuring we have a valid value)
          let entryType = 'education'
          
          if (entry.entry_type === 'education') {
            entryType = 'education'
          } else if (entry.entry_type === 'experience') {
            entryType = 'experience'
          } else if (entry.entry_type === 'activity') {
            entryType = 'activity'
          }
          
          console.log(`📄 Processing ${entryType} entry ${entry.id}`)
          
          // Get all reference documents for this entry
          const docsResponse = await fetch(`${CV_CONFIG.api.cvs}/${cvId}/${entryType}_entries/${entry.id}/reference_documents`, {
            method: 'GET',
            headers: {
              'Accept': 'application/json',
              'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]')?.getAttribute('content') || ''
            }
          })
          
          if (!docsResponse.ok) {
            console.warn(`⚠️ Failed to fetch documents for ${entryType} entry ${entry.id}:`, docsResponse.statusText)
            continue
          }
          
          const docsData = await docsResponse.json()
          
          if (docsData.success && docsData.documents && docsData.documents.length > 0) {
            console.log(`📁 Found ${docsData.documents.length} documents for ${entryType} entry ${entry.id}`)
            
            // Process each document
            for (const doc of docsData.documents) {
              try {
                console.log(`📄 Fetching document: ${doc.original_filename}`)
                
                // Fetch the actual PDF file
                const pdfResponse = await fetch(`${CV_CONFIG.api.cvs}/${cvId}/${entryType}_entries/${entry.id}/reference_documents/${doc.id}`, {
                  method: 'GET',
                  headers: {
                    'Accept': 'application/pdf',
                    'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]')?.getAttribute('content') || ''
                  }
                })
                
                if (pdfResponse.ok) {
                  const pdfBytes = await pdfResponse.arrayBuffer()
                  const pdfDoc = await PDFDocument.load(pdfBytes)
                  
                  // Copy all pages from this document to the combined document
                  const pageIndices = pdfDoc.getPageIndices()
                  const copiedPages = await combinedReferencesDoc.copyPages(pdfDoc, pageIndices)
                  
                  // Add all pages
                  copiedPages.forEach((page) => combinedReferencesDoc.addPage(page))
                  
                  console.log(`✅ Added ${pageIndices.length} pages from ${doc.original_filename}`)
                } else {
                  console.warn(`⚠️ Failed to fetch PDF for document ${doc.id}:`, pdfResponse.statusText)
                }
              } catch (docError) {
                console.error(`❌ Error processing document ${doc.id}:`, docError)
              }
            }
          } else {
            console.log(`ℹ️ No documents found for ${entryType} entry ${entry.id}`)
          }
        } catch (entryError) {
          console.error(`❌ Error processing ${entry.entry_type} entry ${entry.id}:`, entryError)
        }
      }
      
      // Check if we actually added any pages
      const pageCount = combinedReferencesDoc.getPageCount()
      if (pageCount === 0) {
        console.warn('⚠️ No reference document pages were successfully processed')
        return null
      }
      
      console.log(`📚 Created combined references document with ${pageCount} pages`)
      
      // Return the combined references PDF as ArrayBuffer
      return await combinedReferencesDoc.save()
    } catch (error) {
      console.error('❌ Error fetching references PDF:', error)
      throw error
    }
  }

  /**
   * Combine CV PDF and references PDF into a single document
   */
  const combinePdfs = async (cvPdfArrayBuffer, referencesPdfArrayBuffer) => {
    try {
      console.log('🔄 Combining CV and references PDFs...')
      
      // Create a new PDF document
      const combinedDoc = await PDFDocument.create()
      
      // Load the CV PDF
      const cvDoc = await PDFDocument.load(cvPdfArrayBuffer)
      const cvPages = await combinedDoc.copyPages(cvDoc, cvDoc.getPageIndices())
      
      // Add CV pages first
      cvPages.forEach(page => combinedDoc.addPage(page))
      console.log(`📄 Added ${cvPages.length} CV pages`)
      
      // Add references if they exist
      if (referencesPdfArrayBuffer) {
        const referencesDoc = await PDFDocument.load(referencesPdfArrayBuffer)
        const referencePages = await combinedDoc.copyPages(referencesDoc, referencesDoc.getPageIndices())
        
        // Add reference pages
        referencePages.forEach(page => combinedDoc.addPage(page))
        console.log(`📄 Added ${referencePages.length} reference pages`)
      } else {
        console.log('📄 No references to add - CV only')
      }
      
      const totalPages = combinedDoc.getPageCount()
      console.log(`📚 Final combined document has ${totalPages} pages`)
      
      // Return the combined PDF as bytes
      return await combinedDoc.save()
    } catch (error) {
      console.error('❌ Error combining PDFs:', error)
      throw error
    }
  }

  /**
   * Download PDF blob with given filename
   */
  const downloadPdfBlob = (pdfBytes, filename) => {
    const blob = new Blob([pdfBytes], { type: 'application/pdf' })
    const url = URL.createObjectURL(blob)
    
    const link = document.createElement('a')
    link.href = url
    link.download = filename
    document.body.appendChild(link)
    link.click()
    document.body.removeChild(link)
    
    // Clean up the URL object
    URL.revokeObjectURL(url)
  }

  /**
   * Clear any errors
   */
  const clearReferencesError = () => {
    referencesError.value = ''
  }

  return {
    // State
    hasReferences: GLOBAL_hasReferences,
    referencesInfo: GLOBAL_referencesInfo,
    isCheckingReferences,
    isGeneratingWithReferences,
    referencesError,
    
    // Methods
    setReferenceState,
    checkCvReferences,
    generateCvWithReferences,
    clearReferencesError
  }
}