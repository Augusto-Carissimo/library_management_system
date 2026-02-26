# frozen_string_literal: true

module Dashboard
  class GetLibrarianDashboard
    def call
      {
        total_books: total_books,
        total_borrowed: total_borrowed,
        due_today: due_today,
        overdue_members: overdue_members
      }
    end

    private

    def total_books
      Book.sum(:total_copies)
    end

    def total_borrowed
      Borrowing.active.count
    end

    def due_today
      Borrowing.due_today.count
    end

    def overdue_members
      Borrowing.overdue.includes(:user, :book).map do |borrowing|
        user = borrowing.user
        book = borrowing.book

        {
          borrowing_id: borrowing.id,
          user_id: user.id,
          name: (user.respond_to?(:name) ? user.name : nil),
          email: user.email,
          book_title: book.title,
          due_at: borrowing.due_at,
          days_overdue: borrowing.days_overdue
        }
      end
    end
  end
end
