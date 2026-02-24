# frozen_string_literal: true

module Borrowings
  class ReturnBorrowing
    def initialize(repository: Borrowing)
      @repository = repository
    end

    def call(user:, id:)
      borrowing = @repository.active.find_by!(id: id, user: user)
      borrowing.return!
    end
  end
end
