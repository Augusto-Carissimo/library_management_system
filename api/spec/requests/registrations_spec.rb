# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Registrations (sign up)', type: :request do
  let(:json_headers) { { 'Content-Type' => 'application/json', 'ACCEPT' => 'application/json' } }

  describe 'POST /users' do
    let(:valid_params) do
      {
        user: {
          email: 'newuser@example.com',
          password: 'password123',
          password_confirmation: 'password123'
        }
      }
    end

    context 'with valid params' do
      it 'creates a user and returns success' do
        expect do
          post user_registration_path,
               params: valid_params.to_json,
               headers: json_headers
        end
          .to change(User, :count).by(1)

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json['message']).to eq("You've registered successfully")
        expect(json['user']).to be_present
        expect(json['user']['email']).to eq('newuser@example.com')
        expect(json['user']['id']).to be_present
      end
    end

    context 'with invalid params' do
      it 'returns unprocessable_entity for duplicate email' do
        create(:user, email: 'taken@example.com')

        post user_registration_path,
             params: {
               user: {
                 email: 'taken@example.com',
                 password: 'password123',
                 password_confirmation: 'password123'
               }
             }.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unprocessable_entity)
        json = response.parsed_body
        expect(json['message']).to eq('Registration failed')
        expect(json['errors']).to be_present
      end

      it 'returns unprocessable_entity when password confirmation does not match' do
        post user_registration_path,
             params: {
               user: {
                 email: 'user@example.com',
                 password: 'password123',
                 password_confirmation: 'different'
               }
             }.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unprocessable_entity)
        json = response.parsed_body
        expect(json['message']).to eq('Registration failed')
        expect(json['errors']).to be_present
      end

      it 'returns unprocessable_entity for invalid email' do
        post user_registration_path,
             params: {
               user: {
                 email: 'not-an-email',
                 password: 'password123',
                 password_confirmation: 'password123'
               }
             }.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unprocessable_entity)
        json = response.parsed_body
        expect(json['message']).to eq('Registration failed')
        expect(json['errors']).to be_present
      end

      it 'returns unprocessable_entity for short password' do
        post user_registration_path,
             params: {
               user: {
                 email: 'user@example.com',
                 password: 'short',
                 password_confirmation: 'short'
               }
             }.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unprocessable_entity)
        json = response.parsed_body
        expect(json['message']).to eq('Registration failed')
        expect(json['errors']).to be_present
      end
    end
  end
end
