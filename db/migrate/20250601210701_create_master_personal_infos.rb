class CreateMasterPersonalInfos < ActiveRecord::Migration[8.0]
  def change
    create_table :master_personal_infos do |t|
      t.references :user, null: false, foreign_key: true
      t.string :full_name
      t.string :email
      t.string :phone
      t.string :location
      t.text :summary
      t.string :linkedin_url
      t.string :github_url
      t.string :portfolio_url
      t.boolean :is_active, default: true
      t.integer :sort_order, default: 0

      t.timestamps
    end

    add_index :master_personal_infos, [:user_id, :is_active]
    add_index :master_personal_infos, :sort_order
  end
end
