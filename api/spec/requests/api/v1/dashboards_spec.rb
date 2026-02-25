# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Dashboard', type: :request do
  let(:json_headers) { { 'Content-Type' => 'application/json', 'ACCEPT' => 'application/json' } }

  let(:librarian) { create(:user, :librarian, password: 'password123', password_confirmation: 'password123') }
  let(:member) { create(:user, password: 'password123', password_confirmation: 'password123') }

  def headers_for(user)
    post user_session_path, params: { user: { email: user.email, password: 'password123' } }, as: :json
    raise 'Sign in failed' unless response.successful?

    json_headers.merge('Authorization' => response.headers['Authorization'])
  end

  describe 'GET /api/v1/dashboard' do
    context 'when unauthenticated' do
      it 'returns unauthorized' do
        get api_v1_dashboard_path, headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'when authenticated as librarian' do
      it 'returns librarian dashboard data with aggregates and overdue members' do
        # Books
        book1 = create(:book, title: 'Book One', total_copies: 3)
        book2 = create(:book, title: 'Book Two', total_copies: 2)

        # Users
        user1 = create(:user)
        user2 = create(:user)

        # Borrowings
        overdue_borrowing = create(:borrowing, user: user1, book: book1, due_at: 2.days.ago, returned_at: nil)
        due_today_borrowing = create(:borrowing, user: user2, book: book2,
                                                  due_at: Time.zone.now.end_of_day, returned_at: nil)
        create(:borrowing, :returned, user: user1, book: book2) # returned, should not count as active/overdue

        get api_v1_dashboard_path, headers: headers_for(librarian)

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        data = json['data']

        expect(data['total_books']).to eq(5)
        expect(data['total_borrowed']).to eq(2) # overdue + due_today
        expect(data['due_today']).to eq(1)

        overdue_members = data['overdue_members']
        expect(overdue_members).to be_an(Array)
        expect(overdue_members.size).to eq(1)

        entry = overdue_members.first
        expect(entry['user_id']).to eq(user1.id)
        expect(entry['email']).to eq(user1.email)
        expect(entry['book_title']).to eq(book1.title)
        expect(entry['due_at']).to be_present
        expect(entry['days_overdue']).to be >= 1
        expect(entry).to have_key('name') # may be nil if User has no name
      end
    end

    context 'when authenticated as member' do
      it 'returns member dashboard data with categorized borrowings' do
        book1 = create(:book, title: 'Book One', author: 'Author One', total_copies: 3)
        book2 = create(:book, title: 'Book Two', author: 'Author Two', total_copies: 2)
        book3 = create(:book, title: 'Book Three', author: 'Author Three', total_copies: 1)

        # Borrowings for this member
        active_borrowing = create(:borrowing, user: member, book: book1,
                                               due_at: 1.week.from_now, returned_at: nil)
        overdue_borrowing = create(:borrowing, user: member, book: book2,
                                                due_at: 3.days.ago, returned_at: nil)
        returned_borrowing = create(:borrowing, :returned, user: member, book: book3)

        # Borrowings for someone else (should be ignored)
        other_user = create(:user)
        create(:borrowing, user: other_user, book: book1, returned_at: nil)

        get api_v1_dashboard_path, headers: headers_for(member)

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        data = json['data']

        active = data['active_borrowings']
        overdue = data['overdue_borrowings']
        returned = data['returned_borrowings']

        active_ids = active.map { |b| b['borrowing_id'] }
        overdue_ids = overdue.map { |b| b['borrowing_id'] }
        returned_ids = returned.map { |b| b['borrowing_id'] }

        expect(active_ids).to match_array([active_borrowing.id, overdue_borrowing.id])
        expect(overdue_ids).to contain_exactly(overdue_borrowing.id)
        expect(returned_ids).to contain_exactly(returned_borrowing.id)

        # Check shape of a borrowing entry
        sample = active.first
        expect(sample.keys).to include('borrowing_id', 'book_title', 'author', 'borrowed_at',
                                       'due_at', 'returned_at', 'overdue', 'days_overdue')

        # Overdue flag and days_overdue correctness
        overdue_entry = overdue.first
        expect(overdue_entry['overdue']).to be true
        expect(overdue_entry['days_overdue']).to be >= 1
      end
    end
  end
end
