# frozen_string_literal: true

FactoryBot.define do
  factory :borrowing do
    association :user
    association :book, total_copies: 2
    borrowed_at { Time.current }
    due_at { 14.days.from_now }
    returned_at { nil }

    trait :returned do
      returned_at { Time.current }
    end

    trait :overdue do
      due_at { 2.days.ago }
      returned_at { nil }
    end
  end
end
