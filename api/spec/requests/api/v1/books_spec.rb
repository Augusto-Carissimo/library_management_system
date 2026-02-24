# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Books', type: :request do
  let(:json_headers) { { 'Content-Type' => 'application/json', 'ACCEPT' => 'application/json' } }

  def librarian_headers
    post user_session_path, params: { user: { email: librarian.email, password: 'password123' } }, as: :json
    raise "Sign in failed" unless response.successful?

    json_headers.merge('Authorization' => response.headers['Authorization'])
  end

  def member_headers
    post user_session_path, params: { user: { email: member.email, password: 'password123' } }, as: :json
    raise "Sign in failed" unless response.successful?

    json_headers.merge('Authorization' => response.headers['Authorization'])
  end

  let(:librarian) { create(:user, :librarian, password: 'password123', password_confirmation: 'password123') }
  let(:member) { create(:user, password: 'password123', password_confirmation: 'password123') }

  describe 'GET /api/v1/books' do
    context 'when no books exist' do
      it 'returns success with empty data and meta' do
        get api_v1_books_path, headers: json_headers

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json['data']).to eq([])
        expect(json['meta']).to include(
          'current_page' => 1,
          'total_pages' => 0,
          'total' => 0
        )
      end
    end

    context 'when books exist' do
      let!(:book1) { create(:book, title: 'Rails Guide', author: 'Jane Doe', genre: 'Technical', description: 'Learn Rails', published_at: '2020-01-15') }
      let!(:book2) { create(:book, title: 'Ruby Basics', author: 'John Smith', genre: 'Technical') }

      it 'returns success with data array and meta' do
        get api_v1_books_path, headers: json_headers

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json['data']).to be_an(Array)
        expect(json['data'].size).to eq(2)
        expect(json['meta']).to include(
          'current_page' => 1,
          'total_pages' => 1,
          'total' => 2
        )
      end

      it 'returns each book with id, title, author, genre, description, published_at' do
        get api_v1_books_path, headers: json_headers

        json = response.parsed_body
        first = json['data'].find { |b| b['id'] == book1.id }
        expect(first).to include(
          'title' => 'Rails Guide',
          'author' => 'Jane Doe',
          'genre' => 'Technical',
          'description' => 'Learn Rails'
        )
        expect(first).to have_key('id')
        expect(first).to have_key('published_at')
      end

      it 'filters by search query (q)' do
        get api_v1_books_path, params: { q: 'Rails' }, headers: json_headers

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json['data'].size).to eq(1)
        expect(json['data'].first['title']).to eq('Rails Guide')
        expect(json['meta']['total']).to eq(1)
      end

      it 'filters by genre' do
        create(:book, title: 'Other', author: 'X', genre: 'Fiction')
        get api_v1_books_path, params: { genre: 'Technical' }, headers: json_headers

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json['data'].size).to eq(2)
        expect(json['data'].map { |b| b['genre'] }.uniq).to eq(['Technical'])
      end

      it 'paginates with page and per_page' do
        5.times { create(:book) }
        get api_v1_books_path, params: { page: 2, per_page: 2 }, headers: json_headers

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json['data'].size).to eq(2)
        expect(json['meta']).to include(
          'current_page' => 2,
          'total_pages' => 4,
          'total' => 7
        )
      end

      it 'defaults per_page to 25' do
        get api_v1_books_path, headers: json_headers

        json = response.parsed_body
        expect(json['meta']['current_page']).to eq(1)
        expect(json['data'].size).to eq(2)
      end
    end
  end

  describe 'GET /api/v1/books/:id' do
    let(:book) { create(:book, title: 'Show Book', author: 'Author', genre: 'Mystery', description: 'A description', published_at: '2019-06-01') }

    it 'returns success with the book in data' do
      get api_v1_book_path(book), headers: json_headers

      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json['data']).to include(
        'id' => book.id,
        'title' => 'Show Book',
        'author' => 'Author',
        'genre' => 'Mystery',
        'description' => 'A description'
      )
      expect(json['data']).to have_key('published_at')
    end

    it 'returns not found for invalid id' do
      get api_v1_book_path(id: 999_999), headers: json_headers

      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'POST /api/v1/books' do
    context 'when unauthenticated' do
      it 'returns unauthorized' do
        post api_v1_books_path, params: { book: { title: 'New Book', author: 'Author' } }.to_json, headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'when authenticated as member' do
      it 'returns 403 forbidden' do
        post api_v1_books_path,
             params: { book: { title: 'New Book', author: 'Author' } }.to_json,
             headers: member_headers

        expect(response).to have_http_status(:forbidden)
        expect(response.parsed_body['error']).to eq('Only librarians can manage books')
      end
    end

    context 'when authenticated as librarian' do
      it 'creates a book and returns 201 with data' do
        post api_v1_books_path,
             params: { book: { title: 'New Book', author: 'Jane Doe', genre: 'Fiction', description: 'A story', published_at: '2024-01-15', total_copies: 3 } }.to_json,
             headers: librarian_headers

        expect(response).to have_http_status(:created)
        json = response.parsed_body
        expect(json['data']).to include(
          'title' => 'New Book',
          'author' => 'Jane Doe',
          'genre' => 'Fiction',
          'description' => 'A story',
          'total_copies' => 3
        )
        expect(json['data']).to have_key('id')
        expect(json['data']).to have_key('published_at')
        expect(Book.find_by(title: 'New Book')).to be_present
      end

      it 'returns 422 when params are invalid' do
        post api_v1_books_path,
             params: { book: { title: '', author: '' } }.to_json,
             headers: librarian_headers

        expect(response).to have_http_status(:unprocessable_entity)
        json = response.parsed_body
        expect(json['errors']).to be_an(Array)
        expect(json['errors'].join).to match(/title|author/i)
      end
    end
  end

  describe 'PATCH /api/v1/books/:id' do
    let(:book) { create(:book, title: 'Original', author: 'Original Author', genre: 'Tech', total_copies: 1) }

    context 'when unauthenticated' do
      it 'returns unauthorized' do
        patch api_v1_book_path(book), params: { book: { title: 'Updated' } }.to_json, headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'when authenticated as member' do
      it 'returns 403 forbidden' do
        patch api_v1_book_path(book),
              params: { book: { title: 'Updated' } }.to_json,
              headers: member_headers

        expect(response).to have_http_status(:forbidden)
        expect(response.parsed_body['error']).to eq('Only librarians can manage books')
      end
    end

    context 'when authenticated as librarian' do
      it 'updates the book and returns 200 with data' do
        patch api_v1_book_path(book),
              params: { book: { title: 'Updated Title', author: 'New Author', total_copies: 5 } }.to_json,
              headers: librarian_headers

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json['data']).to include(
          'id' => book.id,
          'title' => 'Updated Title',
          'author' => 'New Author',
          'total_copies' => 5
        )
        expect(book.reload.title).to eq('Updated Title')
        expect(book.reload.total_copies).to eq(5)
      end

      it 'returns 422 when params are invalid' do
        patch api_v1_book_path(book),
              params: { book: { title: '', author: '' } }.to_json,
              headers: librarian_headers

        expect(response).to have_http_status(:unprocessable_entity)
        json = response.parsed_body
        expect(json['errors']).to be_an(Array)
      end

      it 'returns 404 when book does not exist' do
        patch api_v1_book_path(id: 999_999),
              params: { book: { title: 'Updated' } }.to_json,
              headers: librarian_headers

        expect(response).to have_http_status(:not_found)
        expect(response.parsed_body['error']).to eq('Not found')
      end
    end
  end

  describe 'DELETE /api/v1/books/:id' do
    let(:book) { create(:book, title: 'To Delete', author: 'Author') }

    context 'when unauthenticated' do
      it 'returns unauthorized' do
        delete api_v1_book_path(book), headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'when authenticated as member' do
      it 'returns 403 forbidden' do
        delete api_v1_book_path(book), headers: member_headers

        expect(response).to have_http_status(:forbidden)
        expect(response.parsed_body['error']).to eq('Only librarians can manage books')
      end
    end

    context 'when authenticated as librarian' do
      it 'deletes the book and returns 204' do
        delete api_v1_book_path(book), headers: librarian_headers

        expect(response).to have_http_status(:no_content)
        expect(response.body).to be_blank
        expect(Book.find_by(id: book.id)).to be_nil
      end

      it 'returns 404 when book does not exist' do
        delete api_v1_book_path(id: 999_999), headers: librarian_headers

        expect(response).to have_http_status(:not_found)
        expect(response.parsed_body['error']).to eq('Not found')
      end
    end
  end
end
