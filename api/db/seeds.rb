# frozen_string_literal: true

return if Rails.env.production?

require "faker"

SEED_PASSWORD = "pass123"

puts "Cleaning existing data..."
Borrowing.delete_all
Book.delete_all
User.delete_all

puts "Creating users..."

librarian = User.create!(
  email: "librarian@example.com",
  password: SEED_PASSWORD,
  password_confirmation: SEED_PASSWORD,
  role: :librarian
)

members = 5.times.map do |i|
  User.create!(
    email: "member#{i + 1}@example.com",
    password: SEED_PASSWORD,
    password_confirmation: SEED_PASSWORD,
    role: :member
  )
end

puts "Creating 50 books..."

books = 50.times.map do |i|
  Book.create!(
    title: Faker::Book.unique.title,
    author: Faker::Book.author,
    genre: %w[Fiction Nonfiction Sci-Fi Mystery Romance].sample,
    description: Faker::Lorem.paragraph,
    published_at: rand(1980..2023).years.ago.to_date,
    total_copies: 5
  )
end

puts "Creating borrowings (10 per member)..."

yesterday = 1.day.ago
today_end = Time.current.end_of_day
tomorrow = 1.day.from_now
overdue_due_at = 2.days.ago

members.each_with_index do |member, member_index|
  member_books = books.rotate((member_index * 4) % books.size).first(10)

  # 5 returned yesterday
  5.times do |i|
    Borrowing.create!(
      user: member,
      book: member_books[i],
      borrowed_at: 14.days.ago,
      due_at: 7.days.ago,
      returned_at: yesterday
    )
  end

  # 2 overdue (active, due_at in the past)
  2.times do |i|
    Borrowing.create!(
      user: member,
      book: member_books[5 + i],
      borrowed_at: 2.weeks.ago,
      due_at: overdue_due_at,
      returned_at: nil
    )
  end

  # 2 due tomorrow
  2.times do |i|
    Borrowing.create!(
      user: member,
      book: member_books[7 + i],
      borrowed_at: 1.week.ago,
      due_at: tomorrow,
      returned_at: nil
    )
  end

  # 1 due today
  Borrowing.create!(
    user: member,
    book: member_books[9],
    borrowed_at: 1.week.ago,
    due_at: today_end,
    returned_at: nil
  )
end

puts "Done. Created: 1 librarian, 5 members, 50 books, 50 borrowings (25 returned, 10 overdue, 10 due tomorrow, 5 due today)."
puts "Login: librarian@example.com or member1@example.com ... member5@example.com with password: #{SEED_PASSWORD}"
