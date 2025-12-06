class CreateCvTemplates < ActiveRecord::Migration[8.0]
  def change
    create_table :cv_templates do |t|
      t.string :name, null: false
      t.text :description
      t.string :category  # professional, academic, creative, tech
      t.string :industry_focus  # consulting, tech, finance, academic
      t.text :latex_template
      t.text :css_styles
      t.boolean :is_active, default: true
      t.boolean :is_premium, default: false
      t.string :preview_image_url
      t.integer :usage_count, default: 0
      t.json :recommended_sections  # Which sections work best with this template
      t.timestamps

      t.index :category
      t.index :industry_focus
      t.index :is_active
      t.index :is_premium
    end
  end
end 