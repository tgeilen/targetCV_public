#!/usr/bin/env ruby
# Script to check and clean up broken reference documents

require_relative '../config/environment'

puts "=== Reference Documents Cleanup Script ==="
puts "Checking for broken reference documents..."

# Find all reference documents
all_docs = ReferenceDocument.all
puts "Total reference documents found: #{all_docs.count}"

broken_docs = []
working_docs = []

all_docs.each do |doc|
  begin
    # Check if the blob exists in Azure storage
    exists = AzureBlobService.exists?(doc.azure_blob_key, doc.azure_container)
    
    if exists
      working_docs << doc
      puts "✅ ID #{doc.id}: #{doc.original_filename} - Blob exists"
    else
      broken_docs << doc
      puts "❌ ID #{doc.id}: #{doc.original_filename} - Blob missing (#{doc.azure_blob_key})"
    end
  rescue => e
    broken_docs << doc
    puts "⚠️  ID #{doc.id}: #{doc.original_filename} - Error checking blob: #{e.message}"
  end
end

puts "\n=== Summary ==="
puts "Working documents: #{working_docs.count}"
puts "Broken documents: #{broken_docs.count}"

if broken_docs.any?
  puts "\n=== Cleaning up broken documents ==="
  
  broken_docs.each do |doc|
    begin
      # Update the parent entry's has_references flag
      if doc.documentable
        doc.destroy!
        
        # Check if the parent entry still has other references
        remaining_refs = doc.documentable.reference_documents.count
        doc.documentable.update_column(:has_references, remaining_refs > 0)
        
        puts "🗑️  Deleted broken reference document ID #{doc.id}: #{doc.original_filename}"
      else
        puts "⚠️  Document ID #{doc.id} has no parent entry, skipping..."
      end
    rescue => e
      puts "❌ Failed to delete document ID #{doc.id}: #{e.message}"
    end
  end
  
  puts "\n✅ Cleanup completed!"
else
  puts "\n✅ No broken documents found - all references are working!"
end

puts "\n=== Final check ==="
puts "Remaining reference documents: #{ReferenceDocument.count}"