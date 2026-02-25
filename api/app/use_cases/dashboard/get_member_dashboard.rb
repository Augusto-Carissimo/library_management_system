# frozen_string_literal: true

module Dashboard
  class GetMemberDashboard
    def initialize(user:)
      @user = user
    end

    def call
      {
        active_borrowings: serialize_collection(active_borrowings),
        overdue_borrowings: serialize_collection(overdue_borrowings),
        returned_borrowings: serialize_collection(returned_borrowings)
      }
    end

    private

    attr_reader :user

    def base_scope
      Borrowing.where(user: user).includes(:book)
    end

    def active_borrowings
      base_scope.active
    end

    def overdue_borrowings
      base_scope.overdue
    end

    def returned_borrowings
      base_scope.returned
    end

    def serialize_collection(collection)
      collection.map { |borrowing| serialize_borrowing(borrowing) }
    end

    def serialize_borrowing(borrowing)
      book = borrowing.book

      {
        borrowing_id: borrowing.id,
        book_title: book.title,
        author: book.author,
        borrowed_at: borrowing.borrowed_at,
        due_at: borrowing.due_at,
        returned_at: borrowing.returned_at,
        overdue: borrowing.overdue?,
        days_overdue: borrowing.days_overdue
      }
    end
  end
end
