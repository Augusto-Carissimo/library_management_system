class CreateBooks < ActiveRecord::Migration[7.0]
  def change
    enable_extension "pg_trgm" unless extension_enabled?("pg_trgm")

    create_table :books do |t|
      t.string :title, null: false
      t.string :author, null: false
      t.string :genre
      t.text :description
      t.date :published_at

      t.timestamps
    end

    execute "CREATE INDEX index_books_on_title_gin ON books USING gin (title gin_trgm_ops)"
    execute "CREATE INDEX index_books_on_author_gin ON books USING gin (author gin_trgm_ops)"
    execute "CREATE INDEX index_books_on_genre_gin ON books USING gin (genre gin_trgm_ops)"
  end
end
