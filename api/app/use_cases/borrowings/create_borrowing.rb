# frozen_string_literal: true

module Borrowings
  class CreateBorrowing
    DEFAULT_LOAN_DAYS = 14

    def initialize(repository: Borrowing)
      @repository = repository
    end

    def call(user:, book_id:, due_at: nil)
      due_at ||= DEFAULT_LOAN_DAYS.days.from_now
      @repository.create_with_lock!(user: user, book_id: book_id, due_at: due_at)
    end
  end
end
