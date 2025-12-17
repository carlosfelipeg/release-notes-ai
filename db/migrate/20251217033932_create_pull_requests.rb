class CreatePullRequests < ActiveRecord::Migration[7.0]
  def change
    create_table :pull_requests do |t|
      t.references :release, null: false, foreign_key: true
      t.string :title
      t.text :description
      t.text :commits

      t.timestamps
    end
  end
end
