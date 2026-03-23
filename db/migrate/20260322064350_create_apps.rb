class CreateApps < ActiveRecord::Migration[8.1]
  def change
    create_table :apps do |t|
      t.string :name, null: false
      t.string :tagline, null: false
      t.string :image_url, null: false

      t.timestamps
    end

    add_index :apps, :name  # supports ORDER BY name for alphabetical browsing
  end
end
