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

      t.index :created_at
      t.index :target_role
    end
  end
end 