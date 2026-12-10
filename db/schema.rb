# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_11_07_000001) do
  create_table "following_relationships", force: :cascade do |t|
    t.integer "source_id", null: false
    t.integer "target_id", null: false
    t.index ["source_id", "target_id"], name: "index_following_relationships_on_source_id_and_target_id", unique: true
    t.index ["source_id"], name: "index_following_relationships_on_source_id"
    t.index ["target_id"], name: "index_following_relationships_on_target_id"
    t.check_constraint "source_id <> target_id", name: "different_follow_users"
  end

  create_table "photo_shouts", force: :cascade do |t|
    t.string "image_file_name"
    t.string "image_content_type"
    t.integer "image_file_size"
    t.datetime "image_updated_at"
  end

  create_table "shouts", force: :cascade do |t|
    t.integer "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "content_type"
    t.integer "content_id"
    t.index ["content_type", "content_id"], name: "index_shouts_on_content_type_and_content_id"
    t.index ["user_id"], name: "index_shouts_on_user_id"
  end

  create_table "text_shouts", force: :cascade do |t|
    t.string "body"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "username"
    t.string "index"
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "following_relationships", "users", column: "source_id"
  add_foreign_key "following_relationships", "users", column: "target_id"
end
