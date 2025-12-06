#!/usr/bin/env ruby
# Test script to validate reference documents functionality

puts "🧪 Testing Reference Documents System"
puts "=" * 50

# Test 1: Model Loading
puts "\n1. Testing Model Loading..."
begin
  require_relative '../config/environment'
  
  puts "✅ ReferenceDocument model loaded: #{ReferenceDocument.name}"
  puts "✅ AzureBlobService loaded: #{AzureBlobService.name}"
  
  # Test associations
  master_exp = MasterExperienceEntry.new
  puts "✅ MasterExperienceEntry has reference_documents: #{master_exp.respond_to?(:reference_documents)}"
  
  cv_exp = CvExperienceEntry.new
  puts "✅ CvExperienceEntry has reference_documents: #{cv_exp.respond_to?(:reference_documents)}"
  
rescue => e
  puts "❌ Model loading failed: #{e.message}"
  exit 1
end

# Test 2: Database Schema
puts "\n2. Testing Database Schema..."
begin
  # Check if reference_documents table exists
  if ActiveRecord::Base.connection.table_exists?('reference_documents')
    puts "✅ reference_documents table exists"
    
    # Check columns
    columns = ActiveRecord::Base.connection.columns('reference_documents').map(&:name)
    required_columns = %w[documentable_type documentable_id title azure_blob_key original_filename document_type]
    
    missing_columns = required_columns - columns
    if missing_columns.empty?
      puts "✅ All required columns present"
    else
      puts "❌ Missing columns: #{missing_columns.join(', ')}"
    end
  else
    puts "❌ reference_documents table missing"
    exit 1
  end
  
  # Check if tracking fields were added
  %w[master_experience_entries cv_experience_entries master_education_entries cv_education_entries master_activities cv_activity_entries].each do |table|
    if ActiveRecord::Base.connection.column_exists?(table, :has_references)
      puts "✅ #{table} has has_references column"
    else
      puts "❌ #{table} missing has_references column"
    end
  end
  
rescue => e
  puts "❌ Database schema test failed: #{e.message}"
  exit 1
end

# Test 3: Model Validations
puts "\n3. Testing Model Validations..."
begin
  # Test ReferenceDocument validations
  ref_doc = ReferenceDocument.new
  ref_doc.valid?
  
  expected_errors = [:title, :azure_blob_key, :original_filename, :document_type, :file_size_bytes]
  actual_errors = ref_doc.errors.attribute_names
  
  if (expected_errors - actual_errors).empty?
    puts "✅ ReferenceDocument validations working"
  else
    puts "❌ Missing validations for: #{(expected_errors - actual_errors).join(', ')}"
  end
  
  # Test document type validation
  ref_doc.document_type = "invalid_type"
  ref_doc.valid?
  if ref_doc.errors[:document_type].present?
    puts "✅ Document type validation working"
  else
    puts "❌ Document type validation not working"
  end
  
rescue => e
  puts "❌ Model validation test failed: #{e.message}"
end

# Test 4: Routes
puts "\n4. Testing Routes..."
begin
  routes_output = `rails routes | grep reference_documents`
  reference_routes_count = routes_output.lines.count
  
  if reference_routes_count > 0
    puts "✅ Reference document routes found: #{reference_routes_count} routes"
    
    # Check for key HTTP methods
    if routes_output.include?('GET') && routes_output.include?('POST') && 
       routes_output.include?('PATCH') && routes_output.include?('DELETE')
      puts "✅ All CRUD routes present"
    else
      puts "⚠️  Some CRUD routes may be missing"
    end
    
    # Check for special actions
    if routes_output.include?('download') && routes_output.include?('reorder')
      puts "✅ Special actions (download, reorder) present"
    else
      puts "⚠️  Some special actions may be missing"
    end
  else
    puts "❌ No reference document routes found"
  end
  
rescue => e
  puts "❌ Routes test failed: #{e.message}"
end

# Test 5: AzureBlobService (without actual Azure connection)
puts "\n5. Testing AzureBlobService (dry run)..."
begin
  # Test utility methods that don't require Azure connection
  filename = "test document.pdf"
  sanitized = AzureBlobService.send(:sanitize_filename, filename)
  puts "✅ Filename sanitization: '#{filename}' → '#{sanitized}'"
  
  content_type = AzureBlobService.send(:detect_content_type, "document.pdf")
  if content_type == "application/pdf"
    puts "✅ Content type detection working"
  else
    puts "❌ Content type detection failed: got #{content_type}"
  end
  
  # Test unique key generation
  key1 = AzureBlobService.send(:generate_unique_key, "test.pdf")
  key2 = AzureBlobService.send(:generate_unique_key, "test.pdf")
  
  if key1 != key2
    puts "✅ Unique key generation working"
  else
    puts "❌ Keys not unique: #{key1} == #{key2}"
  end
  
rescue => e
  puts "❌ AzureBlobService test failed: #{e.message}"
end

# Test 6: Model Helper Methods
puts "\n6. Testing Model Helper Methods..."
begin
  # Create a test user if needed
  user = User.first || User.create!(
    email: "test@example.com",
    password: "password123",
    password_confirmation: "password123",
    first_name: "Test",
    last_name: "User",
    confirmed_at: Time.current
  )
  
  # Test master experience entry
  master_exp = user.master_experience_entries.build(
    job_title: "Test Developer",
    company: "Test Company"
  )
  
  if master_exp.respond_to?(:has_references?) && master_exp.respond_to?(:references_count)
    puts "✅ MasterExperienceEntry helper methods present"
    
    # Test initial state
    if !master_exp.has_references? && master_exp.references_count == 0
      puts "✅ Initial reference state correct"
    else
      puts "❌ Initial reference state incorrect"
    end
  else
    puts "❌ MasterExperienceEntry helper methods missing"
  end
  
rescue => e
  puts "❌ Model helper methods test failed: #{e.message}"
end

# Test 7: Environment Variables (check what's needed)
puts "\n7. Checking Environment Configuration..."
begin
  required_env_vars = %w[AZURE_STORAGE_CONNECTION_STRING AZURE_STORAGE_CONTAINER]
  
  missing_vars = required_env_vars.select { |var| ENV[var].nil? }
  
  if missing_vars.empty?
    puts "✅ All Azure environment variables set"
    
    # Test connection if credentials are available
    if AzureBlobService.test_connection
      puts "✅ Azure connection test successful"
    else
      puts "⚠️  Azure connection test failed (check credentials)"
    end
  else
    puts "⚠️  Missing environment variables: #{missing_vars.join(', ')}"
    puts "   These will be needed for actual Azure operations"
    puts "   Set AZURE_STORAGE_CONNECTION_STRING with your Azure connection string"
  end
  
rescue => e
  puts "❌ Environment check failed: #{e.message}"
end

puts "\n" + "=" * 50
puts "🧪 Test Summary Complete"
puts "\nNext steps:"
puts "1. Set up Azure Blob Storage credentials if not already done"
puts "2. Test file upload functionality with actual files"
puts "3. Create frontend components for reference management"
puts "4. Implement CV export with references packaging"