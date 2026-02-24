# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Sessions (sign in / sign out)', type: :request do
  let(:json_headers) { { 'Content-Type' => 'application/json', 'ACCEPT' => 'application/json' } }

  describe 'POST /users/sign_in' do
    let(:user) { create(:user, password: 'secret123', password_confirmation: 'secret123') }

    context 'with valid credentials' do
      it 'returns success and user' do
        post user_session_path,
             params: { user: { email: user.email, password: 'secret123' } }.to_json,
             headers: json_headers

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json['message']).to eq('Login successful')
        expect(json['user']).to be_present
        expect(json['user']['id']).to eq(user.id)
        expect(json['user']['email']).to eq(user.email)
      end

      it 'returns Authorization header with JWT' do
        post user_session_path,
             params: { user: { email: user.email, password: 'secret123' } }.to_json,
             headers: json_headers

        expect(response).to have_http_status(:ok)
        expect(response.headers['Authorization']).to be_present
        expect(response.headers['Authorization']).to start_with('Bearer ')
      end
    end

    context 'with invalid credentials' do
      it 'returns unauthorized for wrong password' do
        post user_session_path,
             params: { user: { email: user.email, password: 'wrong' } }.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unauthorized)
        json = response.parsed_body
        expect(json['message'] || json['error']).to be_present
      end

      it 'returns unauthorized for unknown email' do
        post user_session_path,
             params: { user: { email: 'nobody@example.com', password: 'secret123' } }.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unauthorized)
        json = response.parsed_body
        expect(json['message'] || json['error']).to be_present
      end
    end
  end

  describe 'DELETE /users/sign_out' do
    let(:user) { create(:user) }
    let(:valid_credentials) { { email: user.email, password: 'password123' } }


    # it 'debug destroy' do
    #   post '/users/sign_in', params: { user: { email: user.email, password: 'password123' } }, as: :json
    #   token = response.headers['Authorization']

    #   delete '/users/sign_out', headers: { 'Authorization' => token }
    #   puts "STATUS: #{response.status}"
    #   puts "BODY: #{response.body}"
    # end

    it 'logs out the user and returns a success response' do

      post '/users/sign_in', params: { user: valid_credentials }, as: :json
      expect(response).to have_http_status(:ok)
      token_auth = response.headers['Authorization']
      expect(token_auth).to be_present, 'Expected Authorization header from sign_in'

      delete '/users/sign_out', headers: { 'Authorization' => token_auth }

      expect(response).to have_http_status(:ok)
      json_response = response.parsed_body
      expect(json_response['message']).to eq("You've logged out")
    end

    context 'when user is not logged in' do
      it 'returns a success response with a message' do
        delete '/users/sign_out', headers: { 'Authorization' => '' }

        expect(response).to have_http_status(:ok)
        json_response = response.parsed_body
        expect(json_response['message']).to eq('Email or password is incorrect')
      end
    end
  end
end
