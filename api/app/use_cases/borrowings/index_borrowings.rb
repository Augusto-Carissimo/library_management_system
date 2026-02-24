# frozen_string_literal: true

module Borrowings
  class IndexBorrowings
    def initialize(relation: Borrowing)
      @relation = relation
    end

    def call(user:, status: nil)
      scope = @relation.where(user: user)

      case status
      when "active"
        scope = scope.active
      when "overdue"
        scope = scope.overdue
      when "returned"
        scope = scope.returned
      end

      scope
    end
  end
end
