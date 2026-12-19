class CreateIdeas < ActiveRecord::Migration[4.2]
  def change
    create_table :ideas do |t|
      t.string :idea

      t.timestamps null: false
    end
  end
end
