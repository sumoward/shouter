class EnforceFollowIntegrity < ActiveRecord::Migration[8.1]
  def up
    execute <<~SQL
      DELETE FROM following_relationships
      WHERE source_id IS NULL OR target_id IS NULL OR source_id = target_id
        OR source_id NOT IN (SELECT id FROM users) OR target_id NOT IN (SELECT id FROM users)
    SQL
    execute <<~SQL
      DELETE FROM following_relationships
      WHERE id NOT IN (SELECT MIN(id) FROM following_relationships GROUP BY source_id, target_id)
    SQL

    change_column_null :following_relationships, :source_id, false
    change_column_null :following_relationships, :target_id, false
    add_foreign_key :following_relationships, :users, column: :source_id
    add_foreign_key :following_relationships, :users, column: :target_id
    add_check_constraint :following_relationships, "source_id <> target_id", name: :different_follow_users
    add_index :following_relationships, [ :source_id, :target_id ], unique: true
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "Invalid and duplicate relationships were removed"
  end
end
