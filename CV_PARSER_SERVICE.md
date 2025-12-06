# CV Parser Service Documentation

## Overview

The CV Parser Service allows users to upload existing CV files (PDF, Word documents, images) and automatically extract structured data using OCR and LLM technologies. The extracted data is then formatted to work seamlessly with the existing CV builder interface.

## Required Environment Variables

Add the following environment variables to your `.env` file or environment configuration:

### Mistral OCR Configuration
```bash
# Mistral OCR on Azure
MISTRAL_OCR_ENDPOINT=https://your-mistral-endpoint.azure.com/ocr
MISTRAL_OCR_API_KEY=your_mistral_api_key_here
```

### LLM Provider Configuration

Choose between Google Gemini or DeepSeek for CV data extraction:

```bash
# Model Provider Selection
MODEL_PROVIDER=google-gemini  # or "deepseek"

# Google Gemini API (recommended - faster)
GEMINI_API_KEY=your_gemini_api_key_here
# Note: Uses x-goog-api-key header authentication

# DeepSeek API (alternative)
DEEPSEEK_API_KEY=your_deepseek_api_key_here
DEEPSEEK_API_ENDPOINT=https://api.deepseek.com/v1/chat/completions
DEEPSEEK_MODEL=deepseek-chat
```

**Note:** Set `MODEL_PROVIDER=google-gemini` for faster processing with structured JSON output, or `MODEL_PROVIDER=deepseek` for the alternative provider.

## API Endpoint

### POST /api/cv_parser/upload

Upload a CV file for parsing and data extraction.

**Authentication:** Required (user must be logged in)

**Request:**
- Method: POST
- Content-Type: multipart/form-data
- Body: `file` (CV file - PDF, DOC, DOCX, JPG, PNG, TXT)
- File size limit: 10MB

**Response:**
```json
{
  "success": true,
  "message": "CV parsed successfully",
  "cv_data": {
    "personal_info": {
      "full_name": "John Doe",
      "email": "john@example.com",
      "phone": "+1234567890",
      "location": "New York, NY",
      "website": "https://johndoe.com",
      "linkedin_url": "https://linkedin.com/in/johndoe",
      "github_url": "https://github.com/johndoe",
      "professional_summary": "Experienced software engineer..."
    },
    "education_list": [
      {
        "institution": "University of Technology",
        "location": "Boston, MA",
        "program_name": "Computer Science",
        "program_type": "Bachelor's",
        "field_of_study": "Software Engineering",
        "gpa": "3.8",
        "start_month": 9,
        "start_year": 2018,
        "end_month": 5,
        "end_year": 2022,
        "is_current": false,
        "bullet_points": ["Graduated Magna Cum Laude", "Dean's List 4 semesters"]
      }
    ],
    "experience_list": [
      {
        "job_title": "Senior Software Engineer",
        "company": "Tech Corp",
        "company_url": "https://techcorp.com",
        "location": "San Francisco, CA",
        "employment_type": "Full-time",
        "company_description": "Leading technology company",
        "start_month": 6,
        "start_year": 2022,
        "end_month": null,
        "end_year": null,
        "is_current": true,
        "bullet_points": [
          "Led development of microservices architecture",
          "Improved system performance by 40%",
          "Mentored 3 junior developers"
        ],
        "highlighted_skills": ["Python", "React", "AWS"],
        "highlighted_projects": ["E-commerce Platform", "Data Analytics Tool"]
      }
    ],
    "activities_list": [
      {
        "organization": "Tech Community",
        "role": "Volunteer Mentor",
        "location": "San Francisco, CA",
        "activity_type": "Volunteer",
        "url": "https://techcommunity.org",
        "start_month": 1,
        "start_year": 2023,
        "end_month": null,
        "end_year": null,
        "is_current": true,
        "bullet_points": [
          "Mentored 10+ aspiring developers",
          "Organized monthly coding workshops"
        ]
      }
    ],
    "skill_categories_list": [
      {
        "category_name": "Programming Languages",
        "content": "Python, JavaScript, Java, C++, SQL"
      },
      {
        "category_name": "Frameworks & Tools",
        "content": "React, Django, Node.js, Git, Docker, AWS"
      }
    ]
  },
  "metadata": {
    "processing_time_seconds": 3.45,
    "confidence_score": 0.85,
    "ocr_text_length": 1250,
    "validation_warnings": []
  }
}
```

**Error Responses:**

```json
// File too large
{
  "success": false,
  "message": "File too large",
  "errors": ["File size exceeds 10MB limit"]
}

// Unsupported file type
{
  "success": false,
  "message": "Unsupported file type",
  "errors": ["Only PDF, Word documents, images, and text files are supported"]
}

// Parsing failed
{
  "success": false,
  "message": "CV parsing failed",
  "error": "Failed to extract text from file: OCR service unavailable",
  "processing_time": 2.1
}
```

## Supported File Types

- **PDF** (.pdf) - application/pdf
- **Word Documents** (.doc, .docx) - application/msword, application/vnd.openxmlformats-officedocument.wordprocessingml.document
- **Images** (.jpg, .jpeg, .png, .gif) - image/jpeg, image/png, image/gif
- **Text Files** (.txt) - text/plain

## File Size Limits

- Maximum file size: 10MB
- Recommended: Under 5MB for optimal processing speed

## Processing Flow

1. **File Validation** - Check file type, size, and format
2. **OCR Processing** - Extract text using Mistral OCR on Azure
3. **LLM Extraction** - Parse structured data using DeepSeek API
4. **Data Transformation** - Convert to CV builder format
5. **Validation** - Verify extracted data quality
6. **Response** - Return structured data ready for CV builder

## Error Handling

The service handles various error scenarios:

- **File validation errors** (size, format, type)
- **OCR API failures** (timeout, rate limit, invalid response)
- **LLM API failures** (timeout, rate limit, parsing errors)
- **Data extraction failures** (incomplete/invalid data)
- **Network errors**

All errors are logged with detailed information for debugging.

## Rate Limiting

Currently no rate limiting is implemented, but consider adding:
- 10 uploads per user per hour
- 100 uploads per user per day

## Security Considerations

- Files are processed in temporary storage only
- No permanent storage of uploaded CVs
- Authentication required for all uploads
- File type validation prevents malicious uploads

## Future Enhancements

- Background job processing for large files
- Batch upload support
- Confidence scores per field with UI highlighting
- Guest user support with stricter rate limits
- Manual correction UI for low-confidence extractions
- Analytics tracking (extraction success rates, common issues)

## Testing

To test the service:

1. Ensure environment variables are set
2. Start the Rails server
3. Use a tool like Postman or curl to test the endpoint:

```bash
curl -X POST \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -F "file=@/path/to/your/cv.pdf" \
  http://localhost:3000/api/cv_parser/upload
```

## Troubleshooting

### Common Issues

1. **"OCR service unavailable"** - Check Mistral OCR endpoint and API key
2. **"LLM extraction failed"** - Check DeepSeek API key and endpoint
3. **"File too large"** - Reduce file size or implement chunked processing
4. **"Unsupported file type"** - Ensure file is in supported format

### Logs

Check Rails logs for detailed error information:
```bash
tail -f log/development.log
```

Look for entries starting with:
- "CV Parser Metrics:"
- "DeepSeek API error:"
- "Mistral OCR error:"
- "CV parsing failed:"
