# frozen_string_literal: true

module Api
  module V1
    class BooksController < ApplicationController
      BOOK_JSON_ATTRS = %i[id title author genre description published_at].freeze

      def index
        result = Books::IndexBooks.new.call(
          q: params[:q],
          genre: params[:genre],
          page: params[:page],
          per_page: params[:per_page]
        )

        render json: {
          data: result.books.as_json(only: BOOK_JSON_ATTRS),
          meta: result.meta
        }
      end

      def show
        book = Books::ShowBook.new.call(id: params[:id])
        render json: { data: book.as_json(only: BOOK_JSON_ATTRS) }
      end
    end
  end
end
