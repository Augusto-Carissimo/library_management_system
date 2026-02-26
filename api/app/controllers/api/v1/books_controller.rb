# frozen_string_literal: true

module Api
  module V1
    class BooksController < ApplicationController
      before_action :authenticate_user!, only: %i[create update destroy]
      before_action :ensure_librarian!, only: %i[create update destroy]

      BOOK_JSON_ATTRS = %i[id title author genre description published_at total_copies].freeze

      rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity
      rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
      rescue_from ActiveRecord::DeleteRestrictionError, with: :render_delete_restriction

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

      def create
        book = Books::CreateBook.new.call(attributes: book_params)
        render json: { data: book.as_json(only: BOOK_JSON_ATTRS) }, status: :created
      end

      def update
        book = Books::UpdateBook.new.call(id: params[:id], attributes: book_params)
        render json: { data: book.as_json(only: BOOK_JSON_ATTRS) }
      end

      def destroy
        Books::DestroyBook.new.call(id: params[:id])
        head :no_content
      end

      private

      def book_params
        params.require(:book).permit(:title, :author, :genre, :description, :published_at, :total_copies)
      end

      def render_unprocessable_entity(exception)
        render json: { errors: exception.record.errors.full_messages }, status: :unprocessable_entity
      end

      def render_not_found(_exception)
        render json: { error: 'Not found' }, status: :not_found
      end

      def render_delete_restriction(_exception)
        render json: { error: 'Book currently borrowed: cannot remove from catalog yet.' }, status: :unprocessable_entity
      end

      def ensure_librarian!
        return if current_user.librarian?

        render json: { error: 'Only librarians can manage books' }, status: :forbidden
      end
    end
  end
end
