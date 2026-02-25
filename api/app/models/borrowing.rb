# frozen_string_literal: true

class Borrowing < ApplicationRecord
  belongs_to :user
  belongs_to :book

  scope :active, -> { where(returned_at: nil) }
  scope :overdue, -> { active.where("due_at < ?", Time.current) }
  scope :returned, -> { where.not(returned_at: nil) }
  scope :due_today, -> {
    today = Time.zone.today
    active.where(due_at: today.beginning_of_day..today.end_of_day)
  }

  validates :user, presence: true
  validates :book, presence: true
  validates :due_at, presence: true
  validate :book_must_be_available, on: :create
  validate :user_must_not_already_borrow, on: :create
  validate :user_must_be_member, on: :create

  def self.create_with_lock!(user:, book_id:, due_at:)
    transaction do
      book = Book.lock.find(book_id)
      borrowing = new(user: user, book: book, due_at: due_at, borrowed_at: Time.current)
      borrowing.save!
      borrowing
    end
  end

  def active?
    returned_at.nil?
  end

  def overdue?
    active? && due_at.present? && due_at < Time.current
  end

  def days_overdue
    return 0 unless overdue?

    (Time.current.to_date - due_at.to_date).to_i
  end

  def return!
    return self unless returned_at.nil?

    update!(returned_at: Time.current)
    self
  end

  private

  def book_must_be_available
    return unless book

    errors.add(:base, "Book is not available") unless book.available?
  end

  def user_must_not_already_borrow
    return unless user && book

    if self.class.active.where(user_id: user.id, book_id: book.id).exists?
      errors.add(:base, "User already has an active borrowing for this book")
    end
  end

  def user_must_be_member
    return unless user

    errors.add(:base, "Only members can borrow books") unless user.member?
  end
end
