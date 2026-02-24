# frozen_string_literal: true

require "rails_helper"

RSpec.describe Book, type: :model do
  describe "associations" do
    # Add when associations exist, e.g. has_many :loans
  end

  describe "validations" do
    subject { build(:book) }

    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:author) }
  end

  describe "attributes" do
    it "has the expected attributes" do
      book = build(:book)
      expect(book).to respond_to(:title)
      expect(book).to respond_to(:author)
      expect(book).to respond_to(:genre)
      expect(book).to respond_to(:description)
      expect(book).to respond_to(:published_at)
    end

    it "persists title, author, genre, description, and published_at" do
      book = create(:book, title: "The Rails Guide", author: "Jane Doe", genre: "Technical", description: "A great book.", published_at: Date.new(2020, 1, 15))
      expect(book.title).to eq("The Rails Guide")
      expect(book.author).to eq("Jane Doe")
      expect(book.genre).to eq("Technical")
      expect(book.description).to eq("A great book.")
      expect(book.published_at).to eq(Date.new(2020, 1, 15))
    end
  end

  describe ".search_books" do
    it "returns books matching the query on title" do
      create(:book, title: "Ruby on Rails", author: "Alice")
      other = create(:book, title: "Python Basics", author: "Bob")
      results = described_class.search_books("Ruby")
      expect(results).to include(described_class.find_by(title: "Ruby on Rails"))
      expect(results).not_to include(other)
    end

    it "returns books matching the query on author" do
      create(:book, title: "Book One", author: "Jane Smith")
      other = create(:book, title: "Book Two", author: "John Doe")
      results = described_class.search_books("Jane Smith")
      expect(results).to include(described_class.find_by(author: "Jane Smith"))
      expect(results).not_to include(other)
    end

    it "returns books matching the query on genre" do
      create(:book, title: "Tale", author: "X", genre: "Fantasy")
      other = create(:book, title: "Story", author: "Y", genre: "Science")
      results = described_class.search_books("Fantasy")
      expect(results).to include(described_class.find_by(genre: "Fantasy"))
      expect(results).not_to include(other)
    end
  end

  describe "factory" do
    it "builds a valid book" do
      expect(build(:book)).to be_valid
    end

    it "creates a valid book" do
      expect(create(:book)).to be_persisted
    end
  end
end
