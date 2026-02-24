 # frozen_string_literal: true

 module Books
  class ShowBook
    def initialize(repository: Book)
      @repository = repository
    end

    def call(id:)
      @repository.find(id)
    end
  end
 end

