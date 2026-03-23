class App < ApplicationRecord
  validates :name, presence: true
  validates :tagline, presence: true
  validates :image_url, presence: true

  # LIKE is case-insensitive in SQLite by default; swap to ILIKE if migrating to PostgreSQL
  scope :search, ->(query) {
    where("name LIKE :q OR tagline LIKE :q", q: "%#{sanitize_sql_like(query)}%")
  }
end
