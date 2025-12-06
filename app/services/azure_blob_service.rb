class AzureBlobService
  require 'azure/storage/blob'
  require 'base64'
  require 'openssl'
  require 'cgi'
  
  class << self
    def client
      @client ||= begin
        # Parse the connection string into components for the newer Azure SDK
        connection_string = ENV['AZURE_STORAGE_CONNECTION_STRING']
        
        if connection_string.nil? || connection_string.empty?
          raise "AZURE_STORAGE_CONNECTION_STRING environment variable is not set"
        end
        
        # Create client with connection string using the correct method for v2.0+
        Azure::Storage::Blob::BlobService.create_from_connection_string(connection_string)
      end
    end
    
    def upload(file, filename, container = nil)
      container ||= ENV.fetch('AZURE_STORAGE_CONTAINER', 'cv-references')
      blob_key = generate_unique_key(filename)
      
      begin
        # Ensure container exists
        ensure_container_exists(container)
        
        # Upload the file
        client.create_block_blob(
          container,
          blob_key,
          file.read,
          content_type: file.content_type || detect_content_type(filename)
        )
        
        Rails.logger.info "Successfully uploaded blob: #{blob_key} to container: #{container}"
        blob_key
      rescue => e
        Rails.logger.error "Failed to upload blob: #{e.message}"
        raise e
      ensure
        file.rewind if file.respond_to?(:rewind)
      end
    end
    
    def generate_url(blob_key, container = nil, expires_in = 1.hour)
      container ||= ENV.fetch('AZURE_STORAGE_CONTAINER', 'cv-references')
      
      begin
        # For azure-storage-blob v2.0+, use the correct approach
        # The azure-storage-blob v2.0+ doesn't have generate_uri method in the same way
        # We need to use the Azure::Storage::Common::Core::Auth::SharedAccessSignature directly
        
        # Get account info
        account_name_val = account_name
        account_key_val = account_key
        
        # Create the SAS token using the correct v2.0+ approach
        expiry_time = (Time.current + expires_in).utc.strftime('%Y-%m-%dT%H:%M:%SZ')
        
        # Build the canonical resource string for blob SAS
        canonical_resource = "/blob/#{account_name_val}/#{container}/#{blob_key}"
        
        # Create the string to sign for SAS v2
        string_to_sign = [
          'r',                    # permissions (read)
          '',                     # start time (empty)
          expiry_time,           # expiry time
          canonical_resource,    # canonical resource
          '',                    # identifier (empty)
          '',                    # IP (empty)
          'https',               # protocol
          '2020-08-04'          # version
        ].join("\n")
        
        # Generate signature
        signature = Base64.strict_encode64(
          OpenSSL::HMAC.digest('sha256', Base64.decode64(account_key_val), string_to_sign)
        )
        
        # Build SAS token parameters
        sas_params = {
          'sv' => '2020-08-04',      # version
          'sr' => 'b',               # resource (blob)
          'sp' => 'r',               # permissions (read)
          'se' => expiry_time,       # expiry
          'sig' => signature         # signature
        }
        
        # Create the query string
        sas_token = sas_params.map { |k, v| "#{k}=#{CGI.escape(v)}" }.join('&')
        
        # Return the complete signed URL
        signed_url = "https://#{account_name_val}.blob.core.windows.net/#{container}/#{blob_key}?#{sas_token}"
        
        Rails.logger.info "Generated Azure blob URL for #{blob_key}"
        signed_url
        
      rescue => e
        Rails.logger.error "Failed to generate URL for blob #{blob_key}: #{e.message}"
        Rails.logger.error "Full error details: #{e.class}: #{e.message}"
        Rails.logger.error "Backtrace: #{e.backtrace.first(3).join("\n")}"
        
        # Last resort: return the base URL without SAS (will only work for public containers)
        Rails.logger.warn "Returning base URL without SAS token - this may not work for private containers"
        "https://#{account_name}.blob.core.windows.net/#{container}/#{blob_key}"
      end
    end
    
    def delete(blob_key, container = nil)
      container ||= ENV.fetch('AZURE_STORAGE_CONTAINER', 'cv-references')
      
      begin
        client.delete_blob(container, blob_key)
        Rails.logger.info "Successfully deleted blob: #{blob_key} from container: #{container}"
        true
      rescue Azure::Core::Http::HTTPError => e
        if e.status_code == 404
          Rails.logger.warn "Blob #{blob_key} not found in container #{container}"
          true # Consider it successful if already deleted
        else
          Rails.logger.error "Failed to delete blob #{blob_key}: #{e.message}"
          false
        end
      rescue => e
        Rails.logger.error "Failed to delete blob #{blob_key}: #{e.message}"
        false
      end
    end
    
    def exists?(blob_key, container = nil)
      container ||= ENV.fetch('AZURE_STORAGE_CONTAINER', 'cv-references')
      
      begin
        client.get_blob_properties(container, blob_key)
        true
      rescue Azure::Core::Http::HTTPError => e
        if e.status_code == 404
          false
        else
          Rails.logger.error "Error checking blob existence #{blob_key}: #{e.message}"
          false
        end
      rescue => e
        Rails.logger.error "Error checking blob existence #{blob_key}: #{e.message}"
        false
      end
    end
    
    def download_content(blob_key, container = nil)
      container ||= ENV.fetch('AZURE_STORAGE_CONTAINER', 'cv-references')
      
      begin
        blob, content = client.get_blob(container, blob_key)
        content
      rescue => e
        Rails.logger.error "Failed to download blob content #{blob_key}: #{e.message}"
        raise e
      end
    end
    
    def copy_blob(source_blob_key, source_container = nil, target_filename = nil, target_container = nil)
      source_container ||= ENV.fetch('AZURE_STORAGE_CONTAINER', 'cv-references')
      target_container ||= ENV.fetch('AZURE_STORAGE_CONTAINER', 'cv-references')
      
      begin
        # Generate a new unique key for the target blob
        target_blob_key = generate_unique_key(target_filename || source_blob_key)
        
        # Download the source blob content
        blob_content = download_content(source_blob_key, source_container)
        
        # Get the source blob properties to preserve content type
        source_blob_properties = client.get_blob_properties(source_container, source_blob_key)
        source_content_type = source_blob_properties[:content_type] || 'application/octet-stream'
        
        # Ensure target container exists
        ensure_container_exists(target_container)
        
        # Upload to the new location
        client.create_block_blob(
          target_container,
          target_blob_key,
          blob_content,
          content_type: source_content_type
        )
        
        Rails.logger.info "Successfully copied blob from #{source_blob_key} to #{target_blob_key}"
        target_blob_key
      rescue => e
        Rails.logger.error "Failed to copy blob #{source_blob_key}: #{e.message}"
        raise e
      end
    end
    
    # Test connection method
    def test_connection
      begin
        client.list_containers.first
        true
      rescue => e
        Rails.logger.error "Azure connection test failed: #{e.message}"
        false
      end
    end
    
    private
    
    def ensure_container_exists(container)
      begin
        client.create_container(container, public_access_level: nil)
      rescue Azure::Core::Http::HTTPError => e
        # Container already exists (409) is fine
        unless e.status_code == 409
          Rails.logger.error "Failed to create container #{container}: #{e.message}"
          raise e
        end
      end
    end
    
    def generate_unique_key(filename)
      timestamp = Time.current.strftime('%Y%m%d_%H%M%S')
      uuid = SecureRandom.uuid[0..7] # Use shorter UUID for cleaner filenames
      extension = File.extname(filename).downcase
      sanitized_name = sanitize_filename(File.basename(filename, extension))
      
      "#{timestamp}_#{uuid}_#{sanitized_name}#{extension}"
    end
    
    def sanitize_filename(filename)
      # Remove or replace invalid characters for Azure blob names
      filename.gsub(/[^0-9A-Za-z.\-_]/, '_')
              .gsub(/_{2,}/, '_')
              .gsub(/^_+|_+$/, '')
              .slice(0, 50) # Limit length
    end
    
    def detect_content_type(filename)
      extension = File.extname(filename).downcase
      
      case extension
      when '.pdf'
        'application/pdf'
      when '.doc'
        'application/msword'
      when '.docx'
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
      when '.txt'
        'text/plain'
      when '.jpg', '.jpeg'
        'image/jpeg'
      when '.png'
        'image/png'
      when '.gif'
        'image/gif'
      else
        'application/octet-stream'
      end
    end
    
    def generate_manual_sas_url(blob_key, container, expires_in)
      # Manual SAS URL generation for compatibility
      # Use the parsed connection string values instead of client methods
      account_name_val = account_name
      account_key_val = account_key
      
      # Build the canonical resource string
      canonical_resource = "/blob/#{account_name_val}/#{container}/#{blob_key}"
      
      # Set expiry time
      expiry_time = (Time.current + expires_in).utc.strftime('%Y-%m-%dT%H:%M:%SZ')
      
      # Create the string to sign
      string_to_sign = [
        'r',                    # permissions
        '',                     # start time (empty)
        expiry_time,           # expiry time
        canonical_resource,    # canonical resource
        '',                    # identifier (empty)
        '',                    # IP (empty)
        'https',               # protocol
        '2020-08-04'          # version
      ].join("\n")
      
      # Generate signature
      signature = Base64.strict_encode64(
        OpenSSL::HMAC.digest('sha256', Base64.decode64(account_key_val), string_to_sign)
      )
      
      # Build SAS token
      sas_params = {
        'sv' => '2020-08-04',      # version
        'sr' => 'b',               # resource (blob)
        'sp' => 'r',               # permissions (read)
        'se' => expiry_time,       # expiry
        'sig' => signature         # signature
      }
      
      sas_token = sas_params.map { |k, v| "#{k}=#{CGI.escape(v)}" }.join('&')
      
      # Return the complete URL
      "https://#{account_name_val}.blob.core.windows.net/#{container}/#{blob_key}?#{sas_token}"
    end
    
    def account_name
      @account_name ||= parse_connection_string[:account_name]
    end
    
    def account_key
      @account_key ||= parse_connection_string[:account_key]
    end
    
    def parse_connection_string
      @parsed_connection_string ||= begin
        connection_string = ENV['AZURE_STORAGE_CONNECTION_STRING']
        
        if connection_string.nil? || connection_string.empty?
          raise "AZURE_STORAGE_CONNECTION_STRING environment variable is not set"
        end
        
        # Parse the connection string to extract account name and key
        parts = connection_string.split(';').map { |part| part.split('=', 2) }.to_h
        
        {
          account_name: parts['AccountName'],
          account_key: parts['AccountKey']
        }
      end
    end
  end
end