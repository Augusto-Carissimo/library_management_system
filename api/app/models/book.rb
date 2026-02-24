# frozen_string_literal: true

class Book < ApplicationRecord
  include PgSearch::Model

  has_many :borrowings, dependent: :restrict_with_exception
  has_many :active_borrowings, -> { active }, class_name: "Borrowing", inverse_of: :book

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

  def copies_borrowed
    active_borrowings.count
  end

  def copies_available
    total = total_copies.to_i
    available = total - copies_borrowed
    available.negative? ? 0 : available
  end

  def available?
    copies_available.positive?
  end
end
