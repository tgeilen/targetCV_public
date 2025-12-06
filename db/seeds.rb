# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Clear existing data
puts "Clearing existing data..."
CvExport.destroy_all
CvSkillEntry.destroy_all
CvActivityEntry.destroy_all
CvExperienceEntry.destroy_all
CvEducationEntry.destroy_all
CvPersonalInfo.destroy_all
Cv.destroy_all
MasterSkill.destroy_all
MasterActivity.destroy_all
MasterExperienceEntry.destroy_all
MasterEducationEntry.destroy_all
User.destroy_all
CvTemplate.destroy_all

# Create a sample user
puts "Creating sample user..."
user = User.create!(
  email: "john.doe@example.com",
  first_name: "John",
  last_name: "Doe",
  password: "password123",
  email_verified: true
)

# Create master profile data
puts "Creating master profile data..."

# Master Education
education1 = user.master_education_entries.create!(
  institution: "MIT",
  location: "Cambridge, MA",
  program_name: "Bachelor of Science",
  program_type: "Bachelor",
  field_of_study: "Computer Science",
  gpa: "3.8/4.0",
  start_month: 9,
  start_year: 2018,
  end_month: 5,
  end_year: 2022,
  base_bullet_points: [
    "Graduated Magna Cum Laude",
    "Relevant Coursework: Data Structures, Algorithms, Machine Learning"
  ].to_json,
  all_achievements: [
    "Graduated Magna Cum Laude",
    "Relevant Coursework: Data Structures, Algorithms, Machine Learning",
    "Dean's List for 6 semesters",
    "Member of Tau Beta Pi Engineering Honor Society"
  ].to_json
)

# Master Experience
experience1 = user.master_experience_entries.create!(
  job_title: "Software Engineer",
  company: "Google",
  company_url: "https://google.com",
  location: "Mountain View, CA",
  employment_type: "full-time",
  company_description: "Leading technology company",
  start_month: 6,
  start_year: 2022,
  end_month: 12,
  end_year: 2023,
  is_current: false,
  base_bullet_points: [
    "Developed scalable web applications using React and Node.js",
    "Collaborated with cross-functional teams to deliver features"
  ].to_json,
  all_achievements: [
    "Developed scalable web applications using React and Node.js",
    "Collaborated with cross-functional teams to deliver features",
    "Improved application performance by 40% through optimization",
    "Led code reviews and mentored junior developers",
    "Implemented CI/CD pipelines reducing deployment time by 60%"
  ].to_json,
  skills_used: [
    "React", "Node.js", "TypeScript", "PostgreSQL", "Docker", "Kubernetes"
  ].to_json,
  projects_worked_on: [
    "Google Search improvements",
    "Internal developer tools",
    "Performance optimization initiatives"
  ].to_json
)

experience2 = user.master_experience_entries.create!(
  job_title: "Data Scientist",
  company: "Microsoft",
  company_url: "https://microsoft.com",
  location: "Seattle, WA",
  employment_type: "full-time",
  start_month: 1,
  start_year: 2024,
  is_current: true,
  base_bullet_points: [
    "Build machine learning models for product recommendations",
    "Analyze large datasets to derive business insights"
  ].to_json,
  all_achievements: [
    "Build machine learning models for product recommendations",
    "Analyze large datasets to derive business insights",
    "Increased recommendation accuracy by 25%",
    "Deployed models serving 100M+ users daily",
    "Reduced data processing time by 50% using optimized algorithms"
  ].to_json,
  skills_used: [
    "Python", "SQL", "TensorFlow", "Pandas", "Scikit-learn", "Azure", "Spark"
  ].to_json,
  projects_worked_on: [
    "Product recommendation engine",
    "Customer churn prediction model",
    "Real-time analytics dashboard"
  ].to_json
)

# Master Activities
activity1 = user.master_activities.create!(
  organization: "Local Food Bank",
  role: "Volunteer Coordinator",
  location: "San Francisco, CA",
  activity_type: "volunteer",
  url: "https://sfoodbank.org",
  start_month: 1,
  start_year: 2020,
  is_current: true,
  base_bullet_points: [
    "Coordinate weekly food distribution events",
    "Manage team of 15 volunteers"
  ].to_json,
  all_achievements: [
    "Coordinate weekly food distribution events",
    "Manage team of 15 volunteers",
    "Served over 5,000 families in the past year",
    "Implemented new scheduling system improving efficiency by 30%"
  ].to_json,
  skills_demonstrated: [
    "Leadership", "Project Management", "Communication", "Organization"
  ].to_json
)

# Master Skills
programming_skills = [
  { name: "Python", category: "programming", proficiency_level: "expert", years_experience: 5, is_certified: false },
  { name: "JavaScript", category: "programming", proficiency_level: "advanced", years_experience: 4, is_certified: false },
  { name: "SQL", category: "programming", proficiency_level: "advanced", years_experience: 3, is_certified: false },
  { name: "React", category: "frameworks", proficiency_level: "advanced", years_experience: 3, is_certified: false },
  { name: "TensorFlow", category: "frameworks", proficiency_level: "intermediate", years_experience: 2, is_certified: false },
  { name: "Docker", category: "tools", proficiency_level: "intermediate", years_experience: 2, is_certified: false }
]

programming_skills.each do |skill_attrs|
  user.master_skills.create!(
    skill_attrs.merge(
      context_used: [
        "Professional work at #{skill_attrs[:name] == 'Python' ? 'Microsoft' : 'Google'}",
        "Personal projects and open source contributions"
      ].to_json
    )
  )
end

# Create CV Templates
puts "Creating CV templates..."
CvTemplate.create!([
  {
    name: "Professional",
    description: "Clean, professional design suitable for corporate environments",
    category: "professional",
    industry_focus: "tech",
    recommended_sections: ["experience", "education", "skills"].to_json,
    usage_count: 150
  },
  {
    name: "Academic",
    description: "Traditional academic CV format with emphasis on education and research",
    category: "academic",
    industry_focus: "academic",
    recommended_sections: ["education", "research", "publications", "experience"].to_json,
    usage_count: 75
  },
  {
    name: "Tech Focused",
    description: "Modern design optimized for technical roles",
    category: "tech",
    industry_focus: "tech",
    recommended_sections: ["experience", "skills", "projects", "education"].to_json,
    usage_count: 200
  }
])

# Create a sample CV project
puts "Creating sample CV project..."
cv = user.cvs.create!(
  title: "Data Scientist CV - Microsoft Application",
  description: "CV tailored for data science roles at top tech companies",
  target_role: "Data Scientist",
  target_company: "Microsoft",
  status: "published",
  profile_snapshot_at: Time.current
)

# Create CV personal info
cv.create_cv_personal_info!(
  full_name: user.full_name,
  email: user.email,
  phone: "+1 (555) 123-4567",
  location: "San Francisco, CA",
  linkedin_url: "https://linkedin.com/in/johndoe",
  github_url: "https://github.com/johndoe",
  professional_summary: "Experienced Data Scientist with 2+ years building ML models at scale. Proven track record of improving product metrics through data-driven insights."
)

# Create CV entries from master data
cv.cv_education_entries.create!(
  education1.to_cv_entry_attributes.merge(
    master_education_entry: education1,
    sort_order: 0
  )
)

# Add both experiences, but customize for data science role
cv.cv_experience_entries.create!(
  experience2.to_cv_entry_attributes.merge(
    master_experience_entry: experience2,
    sort_order: 0,
    is_highlighted: true,
    relevance_score: "High"
  )
)

cv.cv_experience_entries.create!(
  experience1.to_cv_entry_attributes(
    bullet_points: [
      "Developed data pipeline processing 1TB+ daily using Node.js and PostgreSQL",
      "Built React dashboards for real-time analytics visualization",
      "Applied statistical analysis to improve system performance by 40%"
    ],
    highlighted_skills: ["Node.js", "PostgreSQL", "React", "Data Analysis"]
  ).merge(
    master_experience_entry: experience1,
    sort_order: 1,
    relevance_score: "Medium"
  )
)

cv.cv_activity_entries.create!(
  activity1.to_cv_entry_attributes.merge(
    master_activity: activity1,
    sort_order: 0
  )
)

# Add relevant skills for data science
relevant_skills = user.master_skills.where(name: ["Python", "SQL", "TensorFlow"])
relevant_skills.each_with_index do |skill, index|
  cv.cv_skill_entries.create!(
    skill.to_cv_entry_attributes.merge(
      master_skill: skill,
      sort_order: index,
      is_highlighted: skill.name == "Python"
    )
  )
end

puts "Database seeded successfully!"
puts "Created:"
puts "- 1 User (#{user.email})"
puts "- #{user.master_education_entries.count} Education entries"
puts "- #{user.master_experience_entries.count} Experience entries"
puts "- #{user.master_activities.count} Activities"
puts "- #{user.master_skills.count} Skills"
puts "- #{CvTemplate.count} CV templates"
puts "- 1 CV project with customized content"
