class AddDeviseToUsers < ActiveRecord::Migration[8.0]
  def change
    # Rename existing password_digest to encrypted_password (Devise convention)
    rename_column :users, :password_digest, :encrypted_password
    
    # Rename existing email verification fields to match Devise confirmable
    rename_column :users, :email_verification_token, :confirmation_token
    rename_column :users, :email_verified_at, :confirmed_at
    rename_column :users, :email_verified, :confirmed_at_temp
    
    # Remove the temporary boolean column and use confirmed_at datetime instead
    remove_column :users, :confirmed_at_temp, :boolean
    
    # Add missing Devise fields
    add_column :users, :confirmation_sent_at, :datetime
    add_column :users, :unconfirmed_email, :string
    
    # Add Devise rememberable fields
    add_column :users, :remember_created_at, :datetime
    
    # Add Devise trackable fields (we already have last_sign_in_at)
    add_column :users, :sign_in_count, :integer, default: 0, null: false
    add_column :users, :current_sign_in_at, :datetime
    add_column :users, :current_sign_in_ip, :string
    add_column :users, :last_sign_in_ip, :string
    
    # Add indexes for new Devise fields (confirmation_token index already exists from rename)
    add_index :users, :unconfirmed_email
  end
end
