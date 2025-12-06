# Backend Data Structure Proposal for cv-tool.com - "CV as Project" Approach

## Overview
This proposal implements a "CV as Project" architecture where each CV is an independent snapshot created from the user's master profile. CVs contain duplicated data for historical integrity and performance.

## Core Concept: Master Profile + Independent CV Projects

### Architecture:
1. **Master Profile Tables**: Single source of truth for user's current professional state
2. **CV Project Tables**: Independent copies/snapshots created from master profile
3. **Optional Origin Tracking**: Track where CV data originated for sync capabilities
4. **Historical Integrity**: CVs remain unchanged even when master profile is updated

## Database Schema

### 1. Users Table
```ruby
# db/migrate/create_users.rb
class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.string :email,              null: false
      t.string :first_name
      t.string :last_name
      t.string :password_digest     # For has_secure_password
      t.boolean :email_verified,    default: false
      t.string :email_verification_token
      t.datetime :email_verified_at
      t.string :reset_password_token
      t.datetime :reset_password_sent_at
      t.datetime :last_sign_in_at
      t.timestamps

      t.index :email, unique: true
      t.index :email_verification_token
      t.index :reset_password_token
    end
  end
end
```

### 2. CVs Table (Independent Projects)
```ruby
# db/migrate/create_cvs.rb
class CreateCvs < ActiveRecord::Migration[8.0]
  def change
    create_table :cvs do |t|
      t.references :user, null: true, foreign_key: true  # null: true for guest users
      t.string :title, default: 'My CV'
      t.text :description
      t.string :target_role        # "Data Scientist", "Software Engineer", etc.
      t.string :target_company     # Company this CV is tailored for
      t.string :status, default: 'draft'  # draft, published, archived
      t.boolean :is_public, default: false
      t.string :slug  # For public sharing
      t.datetime :last_edited_at
      t.datetime :profile_snapshot_at  # When this CV was created from profile
      t.json :metadata  # Store version info, export count, etc.
      t.timestamps

      t.index :user_id
      t.index :status
      t.index :slug, unique: true
      t.index :is_public
      t.index :last_edited_at
      t.index :target_role
    end
  end
end
```

### 3. CV Personal Information (CV-specific)
```ruby
# db/migrate/create_cv_personal_infos.rb
class CreateCvPersonalInfos < ActiveRecord::Migration[8.0]
  def change
    create_table :cv_personal_infos do |t|
      t.references :cv, null: false, foreign_key: true
      t.string :full_name
      t.string :email
      t.string :phone
      t.string :location
      t.string :website
      t.string :linkedin_url
      t.string :github_url
      t.text :professional_summary  # Role-specific summary
      t.timestamps

      t.index :cv_id, unique: true  # One-to-one relationship
    end
  end
end
```

## Master Profile Tables (User's Current Professional State)

### 4. Master Education Entries
```ruby
# db/migrate/create_master_education_entries.rb
class CreateMasterEducationEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :master_education_entries do |t|
      t.references :user, null: false, foreign_key: true
      t.string :institution, null: false
      t.string :location
      t.string :program_name
      t.string :program_type  # Bachelor, Master, PhD, Certificate, etc.
      t.string :field_of_study
      t.string :gpa  # "3.8", "3.8/4.0", "First Class Honours", "85%", etc.
      t.integer :start_month
      t.integer :start_year
      t.integer :end_month
      t.integer :end_year
      t.boolean :is_current, default: false
      t.text :base_bullet_points    # JSON array - default/master bullet points
      t.text :all_achievements      # JSON array - comprehensive list of achievements
      t.boolean :is_archived, default: false
      t.timestamps

      t.index :user_id
      t.index [:user_id, :is_archived]
    end
  end
end
```

### 5. Master Experience Entries
```ruby
# db/migrate/create_master_experience_entries.rb
class CreateMasterExperienceEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :master_experience_entries do |t|
      t.references :user, null: false, foreign_key: true
      t.string :job_title, null: false
      t.string :company, null: false
      t.string :company_url
      t.string :location
      t.string :employment_type  # full-time, part-time, contract, intern
      t.text :company_description
      t.integer :start_month
      t.integer :start_year
      t.integer :end_month
      t.integer :end_year
      t.boolean :is_current, default: false
      t.text :base_bullet_points       # JSON array - default description
      t.text :all_achievements         # JSON array - comprehensive achievements
      t.text :skills_used             # JSON array - technologies, tools used
      t.text :projects_worked_on       # JSON array - specific projects
      t.json :role_variations          # Store different job titles for different contexts
      t.boolean :is_archived, default: false
      t.timestamps

      t.index :user_id
      t.index [:user_id, :is_archived]
      t.index :company
    end
  end
end
```

### 6. Master Activities
```ruby
# db/migrate/create_master_activities.rb
class CreateMasterActivities < ActiveRecord::Migration[8.0]
  def change
    create_table :master_activities do |t|
      t.references :user, null: false, foreign_key: true
      t.string :organization, null: false
      t.string :role
      t.string :location
      t.string :activity_type  # extracurricular, volunteer, project, leadership
      t.string :url
      t.integer :start_month
      t.integer :start_year
      t.integer :end_month
      t.integer :end_year
      t.boolean :is_current, default: false
      t.text :base_bullet_points    # JSON array
      t.text :all_achievements      # JSON array
      t.text :skills_demonstrated   # JSON array
      t.boolean :is_archived, default: false
      t.timestamps

      t.index :user_id
      t.index [:user_id, :is_archived]
      t.index :activity_type
    end
  end
end
```

### 7. Master Skills
```ruby
# db/migrate/create_master_skills.rb
class CreateMasterSkills < ActiveRecord::Migration[8.0]
  def change
    create_table :master_skills do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :category  # programming, frameworks, tools, languages, soft_skills
      t.string :proficiency_level  # beginner, intermediate, advanced, expert
      t.integer :years_experience
      t.text :context_used         # JSON - where/how this skill was used
      t.boolean :is_certified      # Professional certification exists
      t.boolean :is_archived, default: false
      t.timestamps

      t.index :user_id
      t.index [:user_id, :category]
      t.index [:user_id, :is_archived]
    end
  end
end
```

## CV Project Tables (Independent Copies)

### 8. CV Education Entries
```ruby
# db/migrate/create_cv_education_entries.rb
class CreateCvEducationEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :cv_education_entries do |t|
      t.references :cv, null: false, foreign_key: true
      t.references :master_education_entry, null: true, foreign_key: true  # Optional origin tracking
      
      # Duplicated fields from master (can be customized for this CV)
      t.string :institution, null: false
      t.string :location
      t.string :program_name
      t.string :program_type
      t.string :field_of_study
      t.string :gpa
      t.integer :start_month
      t.integer :start_year
      t.integer :end_month
      t.integer :end_year
      t.boolean :is_current, default: false
      t.text :bullet_points         # JSON array - customized for this CV
      
      # CV-specific fields
      t.boolean :show_gpa, default: true
      t.text :additional_notes      # Extra context for this CV
      t.integer :sort_order, default: 0
      t.boolean :is_highlighted, default: false
      t.timestamps

      t.index :cv_id
      t.index :master_education_entry_id
      t.index [:cv_id, :sort_order]
    end
  end
end
```

### 9. CV Experience Entries
```ruby
# db/migrate/create_cv_experience_entries.rb
class CreateCvExperienceEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :cv_experience_entries do |t|
      t.references :cv, null: false, foreign_key: true
      t.references :master_experience_entry, null: true, foreign_key: true  # Optional origin tracking
      
      # Duplicated fields from master (can be customized for this CV)
      t.string :job_title, null: false
      t.string :company, null: false
      t.string :company_url
      t.string :location
      t.string :employment_type
      t.text :company_description
      t.integer :start_month
      t.integer :start_year
      t.integer :end_month
      t.integer :end_year
      t.boolean :is_current, default: false
      t.text :bullet_points         # JSON array - customized for this CV
      t.text :highlighted_skills    # JSON array - skills to emphasize
      t.text :highlighted_projects  # JSON array - projects to highlight
      
      # CV-specific fields
      t.text :additional_context    # Extra details for this specific CV
      t.integer :sort_order, default: 0
      t.boolean :is_highlighted, default: false
      t.string :relevance_score     # High, Medium, Low
      t.timestamps

      t.index :cv_id
      t.index :master_experience_entry_id
      t.index [:cv_id, :sort_order]
    end
  end
end
```

### 10. CV Activity Entries
```ruby
# db/migrate/create_cv_activity_entries.rb
class CreateCvActivityEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :cv_activity_entries do |t|
      t.references :cv, null: false, foreign_key: true
      t.references :master_activity, null: true, foreign_key: true  # Optional origin tracking
      
      # Duplicated fields from master (can be customized for this CV)
      t.string :organization, null: false
      t.string :role
      t.string :location
      t.string :activity_type
      t.string :url
      t.integer :start_month
      t.integer :start_year
      t.integer :end_month
      t.integer :end_year
      t.boolean :is_current, default: false
      t.text :bullet_points         # JSON array - customized for this CV
      t.text :highlighted_skills    # JSON array - skills relevant to target role
      
      # CV-specific fields
      t.text :additional_context
      t.integer :sort_order, default: 0
      t.boolean :is_highlighted, default: false
      t.timestamps

      t.index :cv_id
      t.index :master_activity_id
      t.index [:cv_id, :sort_order]
    end
  end
end
```

### 11. CV Skill Entries
```ruby
# db/migrate/create_cv_skill_entries.rb
class CreateCvSkillEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :cv_skill_entries do |t|
      t.references :cv, null: false, foreign_key: true
      t.references :master_skill, null: true, foreign_key: true  # Optional origin tracking
      
      # Duplicated fields from master (can be customized for this CV)
      t.string :name, null: false
      t.string :category
      t.string :proficiency_level
      t.integer :years_experience
      t.text :context_used          # JSON - customized context for this CV
      t.boolean :is_certified
      
      # CV-specific fields
      t.text :additional_context    # How this skill applies to target role
      t.integer :sort_order, default: 0
      t.boolean :is_highlighted, default: false
      t.timestamps

      t.index :cv_id
      t.index :master_skill_id
      t.index [:cv_id, :sort_order]
    end
  end
end
```

## Supporting Tables

### 12. CV Templates
```ruby
# db/migrate/create_cv_templates.rb
class CreateCvTemplates < ActiveRecord::Migration[8.0]
  def change
    create_table :cv_templates do |t|
      t.string :name, null: false
      t.text :description
      t.string :category  # professional, academic, creative, tech
      t.string :industry_focus  # consulting, tech, finance, academic
      t.text :latex_template
      t.text :css_styles
      t.boolean :is_active, default: true
      t.boolean :is_premium, default: false
      t.string :preview_image_url
      t.integer :usage_count, default: 0
      t.json :recommended_sections  # Which sections work best with this template
      t.timestamps

      t.index :category
      t.index :industry_focus
      t.index :is_active
      t.index :is_premium
    end
  end
end
```

### 13. CV Exports
```ruby
# db/migrate/create_cv_exports.rb
class CreateCvExports < ActiveRecord::Migration[8.0]
  def change
    create_table :cv_exports do |t|
      t.references :cv, null: false, foreign_key: true
      t.references :user, null: true, foreign_key: true
      t.string :export_format, default: 'pdf'
      t.string :template_used
      t.string :file_name
      t.integer :file_size_bytes
      t.string :target_role        # What role was this CV exported for
      t.string :target_company     # What company
      t.string :ip_address
      t.string :user_agent
      t.timestamps

      t.index :cv_id
      t.index :user_id
      t.index :created_at
      t.index :target_role
    end
  end
end
```

## Rails Models

### Master Profile Models

```ruby
# app/models/user.rb
class User < ApplicationRecord
  has_secure_password

  has_many :cvs, dependent: :destroy
  has_many :master_education_entries, dependent: :destroy
  has_many :master_experience_entries, dependent: :destroy
  has_many :master_activities, dependent: :destroy
  has_many :master_skills, dependent: :destroy
  has_many :cv_exports, dependent: :destroy

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :first_name, :last_name, presence: true

  def full_name
    "#{first_name} #{last_name}".strip
  end

  # Get user's complete profile for CV creation
  def profile_data
    {
      education: master_education_entries.active.by_recency,
      experience: master_experience_entries.active.by_recency,
      activities: master_activities.active.by_recency,
      skills: master_skills.active.by_category
    }
  end
end

# app/models/master_experience_entry.rb
class MasterExperienceEntry < ApplicationRecord
  belongs_to :user
  has_many :cv_experience_entries, dependent: :nullify  # Don't delete CV entries if master is deleted

  validates :job_title, :company, presence: true
  
  scope :active, -> { where(is_archived: false) }
  scope :by_recency, -> { order(start_year: :desc, start_month: :desc) }

  def base_bullet_points
    JSON.parse(super || '[]')
  rescue JSON::ParserError
    []
  end

  def all_achievements
    JSON.parse(super || '[]')
  rescue JSON::ParserError
    []
  end

  def skills_used
    JSON.parse(super || '[]')
  rescue JSON::ParserError
    []
  end

  # Create a CV entry from this master entry
  def to_cv_entry_attributes(customizations = {})
    attributes.except('id', 'user_id', 'created_at', 'updated_at', 'is_archived')
              .merge(
                bullet_points: customizations[:bullet_points]&.to_json || base_bullet_points.to_json,
                highlighted_skills: customizations[:highlighted_skills]&.to_json,
                additional_context: customizations[:additional_context]
              )
  end
end
```

### CV Project Models

```ruby
# app/models/cv.rb
class Cv < ApplicationRecord
  belongs_to :user, optional: true  # Allow guest users
  
  has_one :cv_personal_info, dependent: :destroy
  has_many :cv_education_entries, -> { order(:sort_order) }, dependent: :destroy
  has_many :cv_experience_entries, -> { order(:sort_order) }, dependent: :destroy
  has_many :cv_activity_entries, -> { order(:sort_order) }, dependent: :destroy
  has_many :cv_skill_entries, -> { order(:sort_order) }, dependent: :destroy
  has_many :cv_exports, dependent: :destroy

  validates :title, presence: true
  validates :status, inclusion: { in: %w[draft published archived] }

  before_save :update_last_edited_at

  # Generate CV data for frontend (same format as before for compatibility)
  def to_hash
    {
      id: id,
      title: title,
      target_role: target_role,
      target_company: target_company,
      personal_info: cv_personal_info&.to_hash || {},
      education_list: cv_education_entries.map(&:to_hash),
      experience_list: cv_experience_entries.map(&:to_hash),
      activities_list: cv_activity_entries.map(&:to_hash),
      skills_list: cv_skill_entries.map(&:to_hash)
    }
  end

  # Check if profile has been updated since this CV was created
  def profile_updated_since_creation?
    return false unless user&.profile_snapshot_at

    user.master_experience_entries.where('updated_at > ?', profile_snapshot_at).exists? ||
    user.master_education_entries.where('updated_at > ?', profile_snapshot_at).exists?
  end

  private

  def update_last_edited_at
    self.last_edited_at = Time.current if changed?
  end
end

# app/models/cv_experience_entry.rb
class CvExperienceEntry < ApplicationRecord
  belongs_to :cv
  belongs_to :master_experience_entry, optional: true

  validates :job_title, :company, presence: true

  def bullet_points
    JSON.parse(super || '[]')
  rescue JSON::ParserError
    []
  end

  def highlighted_skills
    JSON.parse(super || '[]')
  rescue JSON::ParserError
    []
  end

  def to_hash
    attributes.except('id', 'cv_id', 'master_experience_entry_id', 'created_at', 'updated_at')
              .merge(
                'bullet_points' => bullet_points,
                'highlighted_skills' => highlighted_skills
              )
  end

  # Sync this entry with its master (if it has one)
  def sync_from_master!
    return unless master_experience_entry

    update!(master_experience_entry.to_cv_entry_attributes)
  end
end
```

## Service Classes

```ruby
# app/services/cv_creation_service.rb
class CvCreationService
  def self.create_from_profile(user, options = {})
    cv = user.cvs.create!(
      title: options[:title] || "#{options[:target_role]} CV",
      target_role: options[:target_role],
      target_company: options[:target_company],
      profile_snapshot_at: Time.current
    )

    # Create personal info (often customized per CV)
    cv.create_cv_personal_info!(
      full_name: user.full_name,
      email: user.email,
      professional_summary: generate_role_specific_summary(user, options[:target_role])
    )

    # Add selected experiences from master profile
    selected_experience_ids = options[:experience_ids] || suggest_relevant_experiences(user, options[:target_role])
    add_experiences_to_cv(cv, user, selected_experience_ids, options[:target_role])

    # Add education, activities, skills similarly...
    add_education_to_cv(cv, user, options)
    add_activities_to_cv(cv, user, options)
    add_skills_to_cv(cv, user, options)

    cv
  end

  private

  def self.add_experiences_to_cv(cv, user, experience_ids, target_role)
    user.master_experience_entries.where(id: experience_ids).each_with_index do |master_exp, index|
      customizations = customize_for_role(master_exp, target_role)
      
      cv.cv_experience_entries.create!(
        master_exp.to_cv_entry_attributes(customizations).merge(
          master_experience_entry: master_exp,
          sort_order: index
        )
      )
    end
  end

  def self.customize_for_role(experience, target_role)
    case target_role&.downcase
    when 'data scientist', 'data science'
      {
        bullet_points: experience.all_achievements.select { |a| data_science_relevant?(a) },
        highlighted_skills: experience.skills_used.select { |s| data_science_skill?(s) }
      }
    when 'software engineer', 'software engineering'
      {
        bullet_points: experience.all_achievements.select { |a| swe_relevant?(a) },
        highlighted_skills: experience.skills_used.select { |s| swe_skill?(s) }
      }
    else
      {
        bullet_points: experience.base_bullet_points
      }
    end
  end
end

# app/services/cv_sync_service.rb
class CvSyncService
  def self.sync_cv_from_profile(cv)
    synced_count = 0
    
    cv.cv_experience_entries.includes(:master_experience_entry).each do |cv_entry|
      if cv_entry.master_experience_entry
        cv_entry.sync_from_master!
        synced_count += 1
      end
    end
    
    # Update profile snapshot timestamp
    cv.update!(profile_snapshot_at: Time.current)
    
    synced_count
  end
end
```

## Benefits of This Approach

1. **Historical Integrity**: CVs never change once created, maintaining their historical accuracy
2. **Performance**: Simple, fast queries with no complex joins
3. **Independence**: Each CV is completely self-contained
4. **Flexibility**: Full customization without affecting other CVs or master profile
5. **Rapid Creation**: Quick duplication from master profile with role-specific customizations
6. **Optional Sync**: Users can choose to sync changes from master profile when desired
7. **Simple Architecture**: Easy to understand, build, and maintain

## Migration Strategy

1. **Phase 1**: Build master profile tables and basic CV creation
2. **Phase 2**: Add intelligent customization based on target roles
3. **Phase 3**: Add sync capabilities and profile change detection
4. **Phase 4**: Add advanced features like AI-powered suggestions

This "CV as project" approach gives you the flexibility of the master library while maintaining the simplicity and performance of independent CV documents!