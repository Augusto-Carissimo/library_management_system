# frozen_string_literal: true

module Api
  module V1
    class DashboardsController < ApplicationController
      before_action :authenticate_user!

      def show
        data = if current_user.librarian?
                 Dashboard::GetLibrarianDashboard.new.call
               else
                 Dashboard::GetMemberDashboard.new(user: current_user).call
               end

        render json: { data: data }, status: :ok
      end
    end
  end
end
