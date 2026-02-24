# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Borrowings', type: :request do
  let(:json_headers) { { 'Content-Type' => 'application/json', 'ACCEPT' => 'application/json' } }
  let(:user) { create(:user, password: 'password123', password_confirmation: 'password123') }

  def auth_headers
    post user_session_path, params: { user: { email: user.email, password: 'password123' } }, as: :json
    raise "Sign in failed" unless response.successful?

    { 'ACCEPT' => 'application/json', 'Authorization' => response.headers['Authorization'] }
  end

  describe 'GET /api/v1/borrowings' do
    context 'when unauthenticated' do
      it 'returns unauthorized' do
        get api_v1_borrowings_path, headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'when authenticated' do
      it 'returns success with empty data when user has no borrowings' do
        get api_v1_borrowings_path, headers: auth_headers

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json['data']).to eq([])
      end

      it 'returns current user borrowings with expected attributes' do
        book = create(:book, total_copies: 2)
        borrowing = create(:borrowing, user: user, book: book, returned_at: nil)

        get api_v1_borrowings_path, headers: auth_headers

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json['data']).to be_an(Array)
        expect(json['data'].size).to eq(1)
        expect(json['data'].first).to include(
          'id' => borrowing.id,
          'book_id' => book.id,
          'user_id' => user.id
        )
        expect(json['data'].first).to have_key('borrowed_at')
        expect(json['data'].first).to have_key('due_at')
        expect(json['data'].first['returned_at']).to be_nil
      end

      it 'filters by status active' do
        book = create(:book, total_copies: 2)
        create(:borrowing, user: user, book: book, returned_at: nil)
        create(:borrowing, user: user, book: create(:book, total_copies: 2), returned_at: 1.day.ago)

        get api_v1_borrowings_path, params: { status: 'active' }, headers: auth_headers

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json['data'].size).to eq(1)
        expect(json['data'].first['returned_at']).to be_nil
      end

      it 'filters by status returned' do
        book = create(:book, total_copies: 2)
        create(:borrowing, user: user, book: book, returned_at: nil)
        returned_borrowing = create(:borrowing, user: user, book: create(:book, total_copies: 2), returned_at: 1.day.ago)

        get api_v1_borrowings_path, params: { status: 'returned' }, headers: auth_headers

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json['data'].size).to eq(1)
        expect(json['data'].first['id']).to eq(returned_borrowing.id)
        expect(json['data'].first['returned_at']).to be_present
      end

      it 'filters by status overdue' do
        book = create(:book, total_copies: 2)
        overdue_borrowing = create(:borrowing, user: user, book: book, due_at: 2.days.ago, returned_at: nil)
        create(:borrowing, user: user, book: create(:book, total_copies: 2), due_at: 1.week.from_now, returned_at: nil)

        get api_v1_borrowings_path, params: { status: 'overdue' }, headers: auth_headers

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json['data'].size).to eq(1)
        expect(json['data'].first['id']).to eq(overdue_borrowing.id)
      end

      it 'does not return another user borrowings' do
        other_user = create(:user)
        create(:borrowing, user: other_user, book: create(:book, total_copies: 2), returned_at: nil)

        get api_v1_borrowings_path, headers: auth_headers

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json['data']).to eq([])
      end
    end
  end

  describe 'POST /api/v1/borrowings' do
    context 'when unauthenticated' do
      it 'returns unauthorized' do
        book = create(:book, total_copies: 1)

        post api_v1_borrowings_path,
             params: { borrowing: { book_id: book.id } }.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'when authenticated' do
      it 'creates a borrowing and returns 201 with data' do
        book = create(:book, total_copies: 1)

        post api_v1_borrowings_path,
             params: { borrowing: { book_id: book.id } }.to_json,
             headers: auth_headers.merge('Content-Type' => 'application/json')

        expect(response).to have_http_status(:created)
        json = response.parsed_body
        expect(json['data']).to include('book_id' => book.id, 'user_id' => user.id)
        expect(json['data']).to have_key('borrowed_at')
        expect(json['data']).to have_key('due_at')
        expect(json['data']['returned_at']).to be_nil
        expect(Borrowing.count).to eq(1)
      end

      it 'accepts optional due_at' do
        book = create(:book, total_copies: 1)
        due = 7.days.from_now

        post api_v1_borrowings_path,
             params: { borrowing: { book_id: book.id, due_at: due.iso8601 } }.to_json,
             headers: auth_headers.merge('Content-Type' => 'application/json')

        expect(response).to have_http_status(:created)
        json = response.parsed_body
        expect(json['data']['due_at']).to be_present
      end

      it 'returns 422 when book has no copies available' do
        book = create(:book, total_copies: 1)
        create(:borrowing, user: create(:user), book: book, returned_at: nil)

        post api_v1_borrowings_path,
             params: { borrowing: { book_id: book.id } }.to_json,
             headers: auth_headers.merge('Content-Type' => 'application/json')

        expect(response).to have_http_status(:unprocessable_entity)
        json = response.parsed_body
        expect(json['errors']).to be_an(Array)
        expect(json['errors'].join).to match(/not available/i)
      end

      it 'returns 422 when user already has active borrowing for same book' do
        book = create(:book, total_copies: 2)
        create(:borrowing, user: user, book: book, returned_at: nil)

        post api_v1_borrowings_path,
             params: { borrowing: { book_id: book.id } }.to_json,
             headers: auth_headers.merge('Content-Type' => 'application/json')

        expect(response).to have_http_status(:unprocessable_entity)
        json = response.parsed_body
        expect(json['errors'].join).to match(/already has an active borrowing/i)
      end

      it 'returns 404 when book_id does not exist' do
        post api_v1_borrowings_path,
             params: { borrowing: { book_id: 999_999 } }.to_json,
             headers: auth_headers.merge('Content-Type' => 'application/json')

        expect(response).to have_http_status(:not_found)
        json = response.parsed_body
        expect(json['error']).to eq('Not found')
      end

      context 'when authenticated as librarian' do
        let(:user) { create(:user, :librarian, password: 'password123', password_confirmation: 'password123') }

        it 'returns 403 forbidden' do
          book = create(:book, total_copies: 1)

          post api_v1_borrowings_path,
               params: { borrowing: { book_id: book.id } }.to_json,
               headers: auth_headers.merge('Content-Type' => 'application/json')

          expect(response).to have_http_status(:forbidden)
          json = response.parsed_body
          expect(json['error']).to eq('Only members can borrow books')
        end
      end
    end
  end

  describe 'PATCH /api/v1/borrowings/:id/return_book' do
    context 'when unauthenticated' do
      it 'returns unauthorized' do
        borrowing = create(:borrowing, user: user, book: create(:book, total_copies: 2), returned_at: nil)

        patch return_book_api_v1_borrowing_path(borrowing), headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'when authenticated' do
      it 'returns success and sets returned_at' do
        book = create(:book, total_copies: 2)
        borrowing = create(:borrowing, user: user, book: book, returned_at: nil)

        patch return_book_api_v1_borrowing_path(borrowing), headers: auth_headers

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json['data']['returned_at']).to be_present
        expect(borrowing.reload.returned_at).to be_present
      end

      it 'returns 404 when borrowing does not belong to current user' do
        other_user = create(:user)
        borrowing = create(:borrowing, user: other_user, book: create(:book, total_copies: 2), returned_at: nil)

        patch return_book_api_v1_borrowing_path(borrowing), headers: auth_headers

        expect(response).to have_http_status(:not_found)
        json = response.parsed_body
        expect(json['error']).to eq('Not found')
      end

      it 'returns 404 when borrowing id is invalid' do
        patch return_book_api_v1_borrowing_path(id: 999_999), headers: auth_headers

        expect(response).to have_http_status(:not_found)
        json = response.parsed_body
        expect(json['error']).to eq('Not found')
      end
    end
  end
end
