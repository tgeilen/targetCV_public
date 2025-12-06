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