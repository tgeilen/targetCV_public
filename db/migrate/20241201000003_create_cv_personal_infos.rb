class CreateCvPersonalInfos < ActiveRecord::Migration[8.0]
  def change
    create_table :cv_personal_infos do |t|
      t.references :cv, null: false, foreign_key: true, index: { unique: true }
      t.string :full_name
      t.string :email
      t.string :phone
      t.string :location
      t.string :website
      t.string :linkedin_url
      t.string :github_url
      t.text :professional_summary  # Role-specific summary
      t.timestamps
    end
  end
end 