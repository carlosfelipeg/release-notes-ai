class CreateReleases < ActiveRecord::Migration[7.0]
  def change
    create_table :releases do |t|
      t.string :title
      t.text :description
      t.text :dev_notes
      t.text :customer_notes

      t.timestamps
    end
  end
end
