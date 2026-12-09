class NormalizeUserEmails < ActiveRecord::Migration[8.1]
  def up
    if select_value(<<~SQL)
      SELECT 1 FROM users GROUP BY LOWER(TRIM(email)) HAVING COUNT(*) > 1 LIMIT 1
    SQL
      raise "Resolve user email addresses that collide after trimming and lowercasing before migrating."
    end

    execute "UPDATE users SET email = LOWER(TRIM(email))"
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "Original email spelling is not retained"
  end
end
