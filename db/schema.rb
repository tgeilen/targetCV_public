# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_06_16_223705) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "anonymous_cvs", force: :cascade do |t|
    t.string "session_id"
    t.string "ip_address"
    t.string "user_agent"
    t.string "target_role"
    t.string "target_company"
    t.jsonb "cv_data_snapshot"
    t.string "download_format", default: "pdf"
    t.integer "cv_data_size_bytes"
    t.datetime "downloaded_at"
    t.string "conversion_token"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "converted_at"
    t.string "converted_email"
    t.index ["conversion_token"], name: "index_anonymous_cvs_on_conversion_token", unique: true
    t.index ["created_at"], name: "index_anonymous_cvs_on_created_at"
    t.index ["cv_data_snapshot"], name: "index_anonymous_cvs_on_cv_data_snapshot", using: :gin
    t.index ["downloaded_at"], name: "index_anonymous_cvs_on_downloaded_at"
    t.index ["ip_address"], name: "index_anonymous_cvs_on_ip_address"
    t.index ["session_id"], name: "index_anonymous_cvs_on_session_id"
  end

  create_table "cv_activity_entries", force: :cascade do |t|
    t.bigint "cv_id", null: false
    t.bigint "master_activity_id"
    t.string "organization", null: false
    t.string "role"
    t.string "location"
    t.string "activity_type"
    t.string "url"
    t.integer "start_month"
    t.integer "start_year"
    t.integer "end_month"
    t.integer "end_year"
    t.boolean "is_current", default: false
    t.text "bullet_points"
    t.text "highlighted_skills"
    t.text "additional_context"
    t.integer "sort_order", default: 0
    t.boolean "is_highlighted", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "has_references", default: false
    t.text "reference_notes"
    t.index ["cv_id", "sort_order"], name: "index_cv_activity_entries_on_cv_id_and_sort_order"
    t.index ["cv_id"], name: "index_cv_activity_entries_on_cv_id"
    t.index ["has_references"], name: "index_cv_activity_entries_on_has_references"
    t.index ["master_activity_id"], name: "index_cv_activity_entries_on_master_activity_id"
  end

  create_table "cv_education_entries", force: :cascade do |t|
    t.bigint "cv_id", null: false
    t.bigint "master_education_entry_id"
    t.string "institution", null: false
    t.string "location"
    t.string "program_name"
    t.string "program_type"
    t.string "field_of_study"
    t.string "gpa"
    t.integer "start_month"
    t.integer "start_year"
    t.integer "end_month"
    t.integer "end_year"
    t.boolean "is_current", default: false
    t.text "bullet_points"
    t.boolean "show_gpa", default: true
    t.text "additional_notes"
    t.integer "sort_order", default: 0
    t.boolean "is_highlighted", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "has_references", default: false
    t.text "reference_notes"
    t.index ["cv_id", "sort_order"], name: "index_cv_education_entries_on_cv_id_and_sort_order"
    t.index ["cv_id"], name: "index_cv_education_entries_on_cv_id"
    t.index ["has_references"], name: "index_cv_education_entries_on_has_references"
    t.index ["master_education_entry_id"], name: "index_cv_education_entries_on_master_education_entry_id"
  end

  create_table "cv_experience_entries", force: :cascade do |t|
    t.bigint "cv_id", null: false
    t.bigint "master_experience_entry_id"
    t.string "job_title", null: false
    t.string "company", null: false
    t.string "company_url"
    t.string "location"
    t.string "employment_type"
    t.text "company_description"
    t.integer "start_month"
    t.integer "start_year"
    t.integer "end_month"
    t.integer "end_year"
    t.boolean "is_current", default: false
    t.text "bullet_points"
    t.text "highlighted_skills"
    t.text "highlighted_projects"
    t.text "additional_context"
    t.integer "sort_order", default: 0
    t.boolean "is_highlighted", default: false
    t.string "relevance_score"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "has_references", default: false
    t.text "reference_notes"
    t.index ["cv_id", "sort_order"], name: "index_cv_experience_entries_on_cv_id_and_sort_order"
    t.index ["cv_id"], name: "index_cv_experience_entries_on_cv_id"
    t.index ["has_references"], name: "index_cv_experience_entries_on_has_references"
    t.index ["master_experience_entry_id"], name: "index_cv_experience_entries_on_master_experience_entry_id"
  end

  create_table "cv_exports", force: :cascade do |t|
    t.bigint "cv_id", null: false
    t.bigint "user_id"
    t.string "export_format", default: "pdf"
    t.string "template_used"
    t.string "file_name"
    t.integer "file_size_bytes"
    t.string "target_role"
    t.string "target_company"
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "include_references", default: false
    t.integer "references_package_size_bytes"
    t.integer "references_count", default: 0
    t.index ["created_at"], name: "index_cv_exports_on_created_at"
    t.index ["cv_id"], name: "index_cv_exports_on_cv_id"
    t.index ["include_references"], name: "index_cv_exports_on_include_references"
    t.index ["target_role"], name: "index_cv_exports_on_target_role"
    t.index ["user_id"], name: "index_cv_exports_on_user_id"
  end

  create_table "cv_personal_infos", force: :cascade do |t|
    t.bigint "cv_id", null: false
    t.string "full_name"
    t.string "email"
    t.string "phone"
    t.string "location"
    t.string "website"
    t.string "linkedin_url"
    t.string "github_url"
    t.text "professional_summary"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cv_id"], name: "index_cv_personal_infos_on_cv_id", unique: true
  end

  create_table "cv_skill_category_entries", force: :cascade do |t|
    t.bigint "cv_id", null: false
    t.bigint "master_skill_category_id"
    t.string "category_name", null: false
    t.text "content", null: false
    t.integer "sort_order", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cv_id", "sort_order"], name: "index_cv_skill_category_entries_on_cv_id_and_sort_order"
    t.index ["cv_id"], name: "index_cv_skill_category_entries_on_cv_id"
    t.index ["master_skill_category_id"], name: "index_cv_skill_category_entries_on_master_skill_category_id"
  end

  create_table "cv_templates", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.string "category"
    t.string "industry_focus"
    t.text "latex_template"
    t.text "css_styles"
    t.boolean "is_active", default: true
    t.boolean "is_premium", default: false
    t.string "preview_image_url"
    t.integer "usage_count", default: 0
    t.json "recommended_sections"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category"], name: "index_cv_templates_on_category"
    t.index ["industry_focus"], name: "index_cv_templates_on_industry_focus"
    t.index ["is_active"], name: "index_cv_templates_on_is_active"
    t.index ["is_premium"], name: "index_cv_templates_on_is_premium"
  end

  create_table "cvs", force: :cascade do |t|
    t.bigint "user_id"
    t.string "title", default: "My CV"
    t.text "description"
    t.string "target_role"
    t.string "target_company"
    t.string "status", default: "draft"
    t.boolean "is_public", default: false
    t.string "slug"
    t.datetime "last_edited_at"
    t.datetime "profile_snapshot_at"
    t.json "metadata"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "personal_info_snapshot"
    t.jsonb "education_snapshot"
    t.jsonb "experience_snapshot"
    t.jsonb "activities_snapshot"
    t.jsonb "skills_snapshot"
    t.datetime "master_data_snapshot_at"
    t.index ["activities_snapshot"], name: "index_cvs_on_activities_snapshot", using: :gin
    t.index ["education_snapshot"], name: "index_cvs_on_education_snapshot", using: :gin
    t.index ["experience_snapshot"], name: "index_cvs_on_experience_snapshot", using: :gin
    t.index ["is_public"], name: "index_cvs_on_is_public"
    t.index ["last_edited_at"], name: "index_cvs_on_last_edited_at"
    t.index ["master_data_snapshot_at"], name: "index_cvs_on_master_data_snapshot_at"
    t.index ["personal_info_snapshot"], name: "index_cvs_on_personal_info_snapshot", using: :gin
    t.index ["skills_snapshot"], name: "index_cvs_on_skills_snapshot", using: :gin
    t.index ["slug"], name: "index_cvs_on_slug", unique: true
    t.index ["status"], name: "index_cvs_on_status"
    t.index ["target_role"], name: "index_cvs_on_target_role"
    t.index ["user_id"], name: "index_cvs_on_user_id"
  end

  create_table "master_activities", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "organization", null: false
    t.string "role"
    t.string "location"
    t.string "activity_type"
    t.string "url"
    t.integer "start_month"
    t.integer "start_year"
    t.integer "end_month"
    t.integer "end_year"
    t.boolean "is_current", default: false
    t.text "base_bullet_points"
    t.text "all_achievements"
    t.text "skills_demonstrated"
    t.boolean "is_archived", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "has_references", default: false
    t.text "reference_notes"
    t.index ["activity_type"], name: "index_master_activities_on_activity_type"
    t.index ["has_references"], name: "index_master_activities_on_has_references"
    t.index ["user_id", "is_archived"], name: "index_master_activities_on_user_id_and_is_archived"
    t.index ["user_id"], name: "index_master_activities_on_user_id"
  end

  create_table "master_education_entries", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "institution", null: false
    t.string "location"
    t.string "program_name"
    t.string "program_type"
    t.string "field_of_study"
    t.string "gpa"
    t.integer "start_month"
    t.integer "start_year"
    t.integer "end_month"
    t.integer "end_year"
    t.boolean "is_current", default: false
    t.text "base_bullet_points"
    t.text "all_achievements"
    t.boolean "is_archived", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "has_references", default: false
    t.text "reference_notes"
    t.index ["has_references"], name: "index_master_education_entries_on_has_references"
    t.index ["user_id", "is_archived"], name: "index_master_education_entries_on_user_id_and_is_archived"
    t.index ["user_id"], name: "index_master_education_entries_on_user_id"
  end

  create_table "master_experience_entries", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "job_title", null: false
    t.string "company", null: false
    t.string "company_url"
    t.string "location"
    t.string "employment_type"
    t.text "company_description"
    t.integer "start_month"
    t.integer "start_year"
    t.integer "end_month"
    t.integer "end_year"
    t.boolean "is_current", default: false
    t.text "base_bullet_points"
    t.text "all_achievements"
    t.text "skills_used"
    t.text "projects_worked_on"
    t.json "role_variations"
    t.boolean "is_archived", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "has_references", default: false
    t.text "reference_notes"
    t.index ["company"], name: "index_master_experience_entries_on_company"
    t.index ["has_references"], name: "index_master_experience_entries_on_has_references"
    t.index ["user_id", "is_archived"], name: "index_master_experience_entries_on_user_id_and_is_archived"
    t.index ["user_id"], name: "index_master_experience_entries_on_user_id"
  end

  create_table "master_personal_infos", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "full_name"
    t.string "email"
    t.string "phone"
    t.string "location"
    t.text "summary"
    t.string "linkedin_url"
    t.string "github_url"
    t.string "portfolio_url"
    t.boolean "is_active", default: true
    t.integer "sort_order", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["sort_order"], name: "index_master_personal_infos_on_sort_order"
    t.index ["user_id", "is_active"], name: "index_master_personal_infos_on_user_id_and_is_active"
    t.index ["user_id"], name: "index_master_personal_infos_on_user_id"
  end

  create_table "master_skill_categories", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "category_name", null: false
    t.text "content", null: false
    t.integer "sort_order", default: 0
    t.boolean "is_archived", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "is_archived"], name: "index_master_skill_categories_on_user_id_and_is_archived"
    t.index ["user_id", "sort_order"], name: "index_master_skill_categories_on_user_id_and_sort_order"
    t.index ["user_id"], name: "index_master_skill_categories_on_user_id"
  end

  create_table "reference_documents", force: :cascade do |t|
    t.string "documentable_type", null: false
    t.bigint "documentable_id", null: false
    t.string "title", null: false
    t.text "description"
    t.string "document_type", null: false
    t.string "azure_blob_key", null: false
    t.string "azure_container", default: "cv-references"
    t.string "original_filename", null: false
    t.string "content_type"
    t.integer "file_size_bytes"
    t.integer "sort_order", default: 0
    t.boolean "is_verified", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["azure_blob_key"], name: "idx_ref_docs_on_azure_blob_key", unique: true
    t.index ["document_type"], name: "idx_ref_docs_on_document_type"
    t.index ["documentable_type", "documentable_id", "sort_order"], name: "idx_ref_docs_on_documentable_sort"
    t.index ["documentable_type", "documentable_id"], name: "idx_ref_docs_on_documentable"
    t.index ["documentable_type", "documentable_id"], name: "index_reference_documents_on_documentable"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "first_name"
    t.string "last_name"
    t.string "encrypted_password"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "last_sign_in_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "confirmation_sent_at"
    t.string "unconfirmed_email"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token"
    t.index ["unconfirmed_email"], name: "index_users_on_unconfirmed_email"
  end

  add_foreign_key "cv_activity_entries", "cvs"
  add_foreign_key "cv_activity_entries", "master_activities"
  add_foreign_key "cv_education_entries", "cvs"
  add_foreign_key "cv_education_entries", "master_education_entries"
  add_foreign_key "cv_experience_entries", "cvs"
  add_foreign_key "cv_experience_entries", "master_experience_entries"
  add_foreign_key "cv_exports", "cvs"
  add_foreign_key "cv_exports", "users"
  add_foreign_key "cv_personal_infos", "cvs"
  add_foreign_key "cv_skill_category_entries", "cvs"
  add_foreign_key "cv_skill_category_entries", "master_skill_categories"
  add_foreign_key "cvs", "users"
  add_foreign_key "master_activities", "users"
  add_foreign_key "master_education_entries", "users"
  add_foreign_key "master_experience_entries", "users"
  add_foreign_key "master_personal_infos", "users"
  add_foreign_key "master_skill_categories", "users"
end
