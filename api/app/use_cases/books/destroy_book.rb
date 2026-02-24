# frozen_string_literal: true

module Books
  class DestroyBook
    def initialize(repository: Book)
      @repository = repository
    end

    def call(id:)
      book = @repository.find(id)
      book.destroy!
      book
    end
  end
end
