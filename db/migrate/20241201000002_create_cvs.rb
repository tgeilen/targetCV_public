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

      t.index :status
      t.index :slug, unique: true
      t.index :is_public
      t.index :last_edited_at
      t.index :target_role
    end
  end
end 