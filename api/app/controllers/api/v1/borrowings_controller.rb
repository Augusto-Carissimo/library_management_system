# frozen_string_literal: true

module Api
  module V1
    class BorrowingsController < ApplicationController
      # before_action :authenticate_user!
      before_action :ensure_member!, only: [:create]

      BORROWING_JSON_ATTRS = %i[id book_id user_id borrowed_at due_at returned_at].freeze

      rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity
      rescue_from ActiveRecord::RecordNotFound, with: :render_not_found

      def index
        borrowings = Borrowings::IndexBorrowings.new.call(
          user: current_user,
          status: params[:status]
        )

        render json: {
          data: borrowings.as_json(only: BORROWING_JSON_ATTRS)
        }
      end

      def create
        borrowing = Borrowings::CreateBorrowing.new.call(
          user: current_user,
          book_id: borrowing_params[:book_id],
          due_at: borrowing_params[:due_at]
        )

        render json: { data: borrowing.as_json(only: BORROWING_JSON_ATTRS) }, status: :created
      end

      def return_book
        borrowing = Borrowings::ReturnBorrowing.new.call(user: current_user, id: params[:id])

        render json: { data: borrowing.as_json(only: BORROWING_JSON_ATTRS) }
      end

      private

      def borrowing_params
        params.require(:borrowing).permit(:book_id, :due_at)
      end

      def render_unprocessable_entity(exception)
        render json: { errors: exception.record.errors.full_messages }, status: :unprocessable_entity
      end

      def render_not_found(_exception)
        render json: { error: 'Not found' }, status: :not_found
      end

      def ensure_member!
        return if current_user.member?

        render json: { error: 'Only members can borrow books' }, status: :forbidden
      end
    end
  end
end
