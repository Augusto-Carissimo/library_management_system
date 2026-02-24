# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Books', type: :request do
  let(:json_headers) { { 'ACCEPT' => 'application/json' } }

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
end
