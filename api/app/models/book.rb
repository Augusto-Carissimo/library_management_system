# frozen_string_literal: true

class Book < ApplicationRecord
  include PgSearch::Model

  validates :title, presence: true
  validates :author, presence: true

  pg_search_scope :search_books,
                  against: {
                    title: "A",
                    author: "B",
                    genre: "C"
                  },
                  using: {
                    tsearch: { prefix: true },
                    trigram: { threshold: 0.2 }
                  }
end
