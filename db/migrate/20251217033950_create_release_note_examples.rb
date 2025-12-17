class CreateReleaseNoteExamples < ActiveRecord::Migration[7.0]
  def change
    create_table :release_note_examples do |t|
      t.string :title
      t.text :content
      t.string :kind

      t.timestamps
    end
  end
end
