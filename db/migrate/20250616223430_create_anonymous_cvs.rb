class CreateAnonymousCvs < ActiveRecord::Migration[8.0]
  def change
    create_table :anonymous_cvs do |t|
      t.string :session_id
      t.string :ip_address
      t.string :user_agent
      t.string :target_role
      t.string :target_company
      t.jsonb :cv_data_snapshot
      t.string :download_format, default: "pdf"
      t.integer :cv_data_size_bytes
      t.datetime :downloaded_at
      t.string :conversion_token

      t.timestamps
    end

    add_index :anonymous_cvs, :session_id
    add_index :anonymous_cvs, :ip_address
    add_index :anonymous_cvs, :created_at
    add_index :anonymous_cvs, :downloaded_at
    add_index :anonymous_cvs, :conversion_token, unique: true
    add_index :anonymous_cvs, :cv_data_snapshot, using: :gin
  end
end
