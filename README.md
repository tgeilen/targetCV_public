# cv-tool.com

A professional CV creation platform built with Ruby on Rails 8.0 and Vue.js 3, designed specifically for high-stakes career applications in consulting (MBB), investment banking (IB), and private equity (PE). The platform enables users to create multiple targeted CVs from a single master profile, with advanced features including automated CV parsing, reference document management, and professional PDF generation.

## Overview

cv-tool.com solves the problem of creating multiple tailored CVs for different applications by implementing a master profile system. Users build one comprehensive professional profile containing all their experiences, education, and achievements, then generate unlimited targeted CVs by selecting relevant entries for specific roles or companies.

## Key Features

### Master Profile System
- Single source of truth for all professional information
- Store comprehensive achievement lists, multiple bullet point versions, and role-specific details
- Eliminates repetitive data entry when creating new CVs
- Smart reuse of information across multiple CV projects

### CV as Projects Architecture
- Create unlimited independent CV versions from master profile
- Each CV maintains historical integrity with JSONB snapshots
- Role-specific customization (e.g., "McKinsey Business Analyst CV" vs "Goldman Sachs Summer Analyst CV")
- CVs remain unchanged even when master profile is updated

### Automated CV Parsing
- Upload existing CVs (PDF, Word, images) for automatic data extraction
- OCR processing using Mistral OCR on Azure
- LLM-powered structured data extraction (Google Gemini or DeepSeek)
- Seamless integration with CV builder interface

### Reference Document Management
- Attach supporting documents (certificates, transcripts, recommendation letters) to CV entries
- Azure Blob Storage integration with secure signed URLs
- Combine CV with all references into a single professional PDF package
- Polymorphic associations supporting all entry types

### Dual User Modes
- Guest Mode: Create and download CVs immediately without account creation
- Authenticated Mode: Save master profiles, manage multiple CV projects, access advanced features
- Seamless conversion from guest to registered user with data migration

### Real-Time Preview & PDF Generation
- Live preview as you type with professional formatting
- PDF mode showing exact final formatting with proper page breaks
- Client-side PDF generation using html2pdf.js
- Server-side PDF combination for CV + references packages
- Mobile-responsive design for editing on any device

### CV Creation Wizard
- Step-by-step guided process for creating targeted CVs
- Select relevant experiences from master profile
- Upload existing CV for automatic parsing
- Quick duplication and customization of existing CVs

## Tech Stack

### Backend
- **Framework**: Ruby on Rails 8.0
- **Database**: PostgreSQL with JSONB for flexible data storage
- **Authentication**: Devise with email confirmation and password reset
- **File Storage**: Azure Blob Storage for reference documents
- **PDF Processing**: Prawn, combine_pdf, pdf-reader, mini_magick
- **Deployment**: Kamal with Docker

### Frontend
- **Framework**: Vue.js 3.5 with Composition API
- **Styling**: Tailwind CSS 4.x
- **Build Tool**: Vite with vite_rails gem
- **Routing**: Vue Router for SPA navigation
- **PDF Generation**: html2pdf.js for client-side PDF creation
- **State Management**: Vue Composition API with composables

### External Services
- **OCR**: Mistral OCR on Azure
- **LLM**: Google Gemini API or DeepSeek API for CV parsing
- **Storage**: Azure Blob Storage for document management

## Architecture

### Master Profile + CV Projects Pattern

The application implements a "CV as Projects" architecture where:

1. **Master Profile Tables**: Store user's current professional state
   - `master_personal_infos`
   - `master_education_entries`
   - `master_experience_entries`
   - `master_activities`
   - `master_skill_categories`

2. **CV Project Tables**: Independent snapshots created from master profile
   - `cvs` (with JSONB snapshots for historical integrity)
   - `cv_personal_infos`
   - `cv_education_entries`
   - `cv_experience_entries`
   - `cv_activity_entries`
   - `cv_skill_category_entries`

3. **Reference Documents**: Polymorphic table supporting all entry types
   - `reference_documents` (polymorphic association)

### Data Flow

1. User builds comprehensive master profile with all experiences
2. User creates new CV project by selecting relevant entries
3. System creates independent CV with snapshot of selected data
4. User customizes CV for specific role/company
5. CV maintains historical integrity even if master profile changes

## Prerequisites

- Ruby 3.3.7+
- Node.js 18+
- PostgreSQL 9.3+
- Yarn or npm

## Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd targetCV
   ```

2. **Install dependencies**
   ```bash
   bundle install
   npm install
   ```

3. **Configure environment variables**
   
   Create a `.env` file in the root directory with the following variables:
   ```bash
   # Database
   DATABASE_URL=postgresql://localhost/target_cv_development
   
   # Rails
   SECRET_KEY_BASE=your_secret_key_base
   RAILS_MASTER_KEY=your_master_key
   
   # Azure Blob Storage (for reference documents)
   AZURE_STORAGE_CONNECTION_STRING=your_azure_connection_string
   
   # CV Parser Services (optional)
   MISTRAL_OCR_ENDPOINT=your_mistral_endpoint
   MISTRAL_OCR_API_KEY=your_mistral_api_key
   MODEL_PROVIDER=google-gemini
   GEMINI_API_KEY=your_gemini_api_key
   # OR
   DEEPSEEK_API_KEY=your_deepseek_api_key
   DEEPSEEK_API_ENDPOINT=https://api.deepseek.com/v1/chat/completions
   
   # Email (for Devise)
   SMTP_ADDRESS=smtp.example.com
   SMTP_PORT=587
   SMTP_USERNAME=your_smtp_username
   SMTP_PASSWORD=your_smtp_password
   ```

4. **Setup database**
   ```bash
   rails db:create
   rails db:migrate
   ```

5. **Start the development servers**
   ```bash
   bin/dev
   ```

   This starts both Rails server (http://localhost:3000) and Vite dev server (http://localhost:5173) concurrently.

## Project Structure

```
app/
├── controllers/
│   ├── api/              # RESTful API controllers
│   │   ├── cvs_controller.rb
│   │   ├── users_controller.rb
│   │   └── cv_parser/    # CV parsing endpoints
│   └── cv_controller.rb  # Legacy CV controller
├── models/
│   ├── user.rb           # User with master profile relationships
│   ├── cv.rb             # CV model with snapshot logic
│   ├── master_*.rb       # Master profile models
│   ├── cv_*.rb           # CV entry models
│   └── reference_document.rb
├── services/
│   ├── cv_parser_service.rb        # OCR + LLM CV parsing
│   ├── azure_blob_service.rb       # File storage operations
│   ├── cv_references_pdf_service.rb # PDF combination
│   └── anonymous_cv_tracking_service.rb
├── javascript/
│   ├── App.vue                    # Landing page
│   ├── CvCreatorWithPreview.vue   # Main CV editor
│   ├── components/
│   │   ├── CvCreationWizard.vue   # CV creation flow
│   │   ├── ClientSidePreview.vue  # Real-time preview
│   │   └── ...
│   ├── composables/               # Reusable Vue logic
│   │   ├── useCvActions.js
│   │   ├── usePdfGeneration.js
│   │   └── useCvWithReferences.js
│   └── services/
│       ├── ApiService.js
│       └── PdfService.js
└── views/
    └── application/
        └── spa.html.erb  # SPA entry point

config/
├── routes.rb             # API and SPA routes
├── database.yml
├── deploy.yml            # Kamal deployment config
└── initializers/
    └── devise.rb

db/
├── migrate/              # Database migrations
└── schema.rb            # Current database schema
```

## API Endpoints

### Authentication
- `POST /api/users` - User registration
- `POST /api/users/signin` - User login
- `DELETE /api/users/signout` - User logout
- `GET /api/users/current` - Current user info
- `GET /api/users/dashboard` - User dashboard data

### CV Management
- `GET /api/cvs` - List user's CVs
- `POST /api/cvs` - Create new CV
- `GET /api/cvs/:id` - Get CV details
- `PATCH /api/cvs/:id` - Update CV
- `DELETE /api/cvs/:id` - Delete CV
- `POST /api/cvs/:id/duplicate` - Duplicate CV
- `POST /api/cvs/create_from_master` - Create CV from master profile
- `POST /api/cvs/create_from_upload` - Create CV from uploaded file

### Master Profile
- `GET /api/master_data/all` - Get all master data
- `GET /api/master_experience_entries` - List experience entries
- `POST /api/master_experience_entries` - Create experience entry
- Similar endpoints for education, activities, skills

### CV Parser
- `POST /api/cv_parser/upload` - Upload CV for parsing

### Reference Documents
- `POST /api/cvs/:cv_id/:entry_type/:entry_id/reference_documents` - Upload reference
- `GET /api/cvs/:cv_id/references/pdf` - Download CV with all references
- `GET /api/cvs/:cv_id/references/info` - Get reference information

## Key Technical Decisions

### JSONB Snapshots
CVs store JSONB snapshots of master data at creation time, ensuring historical integrity. This allows CVs to remain unchanged even when master profiles are updated, while still maintaining the ability to sync if desired.

### Polymorphic Reference Documents
Reference documents use polymorphic associations to support attachments to any entry type (master or CV entries), reducing code duplication and enabling flexible document management.

### Hybrid PDF Generation
Client-side PDF generation (html2pdf.js) provides instant feedback and preview, while server-side generation (Prawn/combine_pdf) handles complex operations like combining CV with multiple reference documents.

### Guest Mode with Session Storage
Anonymous users can create CVs using session-based storage, with seamless conversion to authenticated accounts. This removes barriers to entry while maintaining data migration paths.

## Development

### Running Tests
```bash
# Rails tests (if implemented)
rails test

# Frontend tests (if implemented)
npm test
```

### Code Quality
```bash
# Ruby linting
bundle exec rubocop

# Security scanning
bundle exec brakeman
```

### Building for Production
```bash
# Precompile assets
rails assets:precompile

# Build with Vite
npm run build
```

## Deployment

The application is configured for deployment with Kamal. See `config/deploy.yml` for deployment configuration.

Key deployment requirements:
- PostgreSQL database
- Azure Blob Storage account (for reference documents)
- Environment variables configured on deployment server
- SSL certificate for production domain

## Documentation

Additional documentation available:
- `CV_PARSER_SERVICE.md` - CV parsing service documentation
- `REFERENCE_DOCUMENTS_SUMMARY.md` - Reference documents implementation
- `PRODUCT_SUMMARY.md` - Product overview and features
- `EMAIL_SETUP.md` - Email configuration guide

## License

This project is private and proprietary.

## Contributing

This is a private project. For questions or contributions, please contact the repository owner.
