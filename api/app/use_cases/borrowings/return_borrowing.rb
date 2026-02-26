# frozen_string_literal: true

module Borrowings
  class ReturnBorrowing
    def initialize(repository: Borrowing)
      @repository = repository
    end

    def call(user:, id:)
      borrowing =
        if user.respond_to?(:librarian?) && user.librarian?
          @repository.active.find_by!(id: id)
        else
          @repository.active.find_by!(id: id, user: user)
        end
      borrowing.return!
    end
  end
end
