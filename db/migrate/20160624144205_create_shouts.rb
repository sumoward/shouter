class CreateShouts < ActiveRecord::Migration[4.2]
  def change
    create_table :shouts do |t|
      t.string :body
      t.belongs_to :user, index: true, foreign_key: true

      t.timestamps null: false
    end
  end
end
