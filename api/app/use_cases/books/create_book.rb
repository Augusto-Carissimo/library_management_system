# frozen_string_literal: true

module Books
  class CreateBook
    def initialize(repository: Book)
      @repository = repository
    end

    def call(attributes:)
      @repository.create!(attributes)
    end
  end
end
