class AddConversionFieldsToAnonymousCvs < ActiveRecord::Migration[8.0]
  def change
    add_column :anonymous_cvs, :converted_at, :datetime
    add_column :anonymous_cvs, :converted_email, :string
  end
end
