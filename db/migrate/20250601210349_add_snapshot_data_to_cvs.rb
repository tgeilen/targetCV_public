class AddSnapshotDataToCvs < ActiveRecord::Migration[8.0]
  def change
    add_column :cvs, :personal_info_snapshot, :jsonb
    add_column :cvs, :education_snapshot, :jsonb
    add_column :cvs, :experience_snapshot, :jsonb
    add_column :cvs, :activities_snapshot, :jsonb
    add_column :cvs, :skills_snapshot, :jsonb
    
    # Add indexes for JSON columns for better query performance
    add_index :cvs, :personal_info_snapshot, using: :gin
    add_index :cvs, :education_snapshot, using: :gin
    add_index :cvs, :experience_snapshot, using: :gin
    add_index :cvs, :activities_snapshot, using: :gin
    add_index :cvs, :skills_snapshot, using: :gin
    
    # Add a timestamp to track when snapshots were taken
    add_column :cvs, :master_data_snapshot_at, :datetime
    add_index :cvs, :master_data_snapshot_at
  end
end
