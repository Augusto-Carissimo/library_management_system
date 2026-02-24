# frozen_string_literal: true

module Books
  class UpdateBook
    def initialize(repository: Book)
      @repository = repository
    end

    def call(id:, attributes:)
      book = @repository.find(id)
      book.update!(attributes)
      book
    end
  end
end
