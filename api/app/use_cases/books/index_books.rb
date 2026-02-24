 # frozen_string_literal: true

 module Books
  class IndexBooks
    Result = Struct.new(:books, :meta, keyword_init: true)

    def initialize(repository: Book)
      @repository = repository
    end

    def call(q:, genre:, page:, per_page:)
      scope = @repository.all
      scope = scope.search_books(q) if q.present?
      scope = scope.where(genre: genre) if genre.present?

      per_page = (per_page.presence || 25).to_i
      scope = scope.page(page).per(per_page)

      Result.new(
        books: scope,
        meta: {
          current_page: scope.current_page,
          total_pages: scope.total_pages,
          total: scope.total_count
        }
      )
    end
  end
 end

