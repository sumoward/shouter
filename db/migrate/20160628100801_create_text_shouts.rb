class CreateTextShouts < ActiveRecord::Migration[4.2]
  def change
    create_table :text_shouts do |t|
      t.string :body

    end
  end
end
