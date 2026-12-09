class CreatePhotoShouts < ActiveRecord::Migration[4.2]
  def change
    create_table :photo_shouts do |t|
      t.string :image_file_name
      t.string :image_content_type
      t.integer :image_file_size
      t.datetime :image_updated_at
    end
  end
end
