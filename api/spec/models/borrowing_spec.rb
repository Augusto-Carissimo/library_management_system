# frozen_string_literal: true

require "rails_helper"

RSpec.describe Borrowing, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:book) }
  end

  describe "validations" do
    subject { build(:borrowing) }

    it { is_expected.to validate_presence_of(:user) }
    it { is_expected.to validate_presence_of(:book) }
    it { is_expected.to validate_presence_of(:due_at) }
  end

  describe "custom validations on create" do
    it "is invalid when book has no copies available" do
      book = create(:book, total_copies: 1)
      create(:borrowing, book: book, user: create(:user), returned_at: nil)
      borrowing = build(:borrowing, book: book, user: create(:user))

      expect(borrowing).not_to be_valid
      expect(borrowing.errors[:base]).to include("Book is not available")
    end

    it "is invalid when user already has active borrowing for same book" do
      user = create(:user)
      book = create(:book, total_copies: 2)
      create(:borrowing, user: user, book: book, returned_at: nil)
      borrowing = build(:borrowing, user: user, book: book)

      expect(borrowing).not_to be_valid
      expect(borrowing.errors[:base]).to include("User already has an active borrowing for this book")
    end

    it "is valid when user has returned the same book before" do
      user = create(:user)
      book = create(:book, total_copies: 2)
      create(:borrowing, :returned, user: user, book: book)
      borrowing = build(:borrowing, user: user, book: book)

      expect(borrowing).to be_valid
    end

    it "is invalid when user is not a member" do
      user = create(:user, :librarian)
      book = create(:book, total_copies: 2)
      borrowing = build(:borrowing, user: user, book: book)

      expect(borrowing).not_to be_valid
      expect(borrowing.errors[:base]).to include("Only members can borrow books")
    end
  end

  describe "scopes" do
    describe ".active" do
      it "returns borrowings with returned_at nil" do
        active_borrowing = create(:borrowing, returned_at: nil)
        create(:borrowing, :returned)

        expect(described_class.active).to contain_exactly(active_borrowing)
      end
    end

    describe ".overdue" do
      it "returns active borrowings with due_at in the past" do
        overdue_borrowing = create(:borrowing, :overdue)
        create(:borrowing, due_at: 1.week.from_now, returned_at: nil)
        create(:borrowing, :returned)

        expect(described_class.overdue).to contain_exactly(overdue_borrowing)
      end
    end

    describe ".returned" do
      it "returns borrowings with returned_at set" do
        returned_borrowing = create(:borrowing, :returned)
        create(:borrowing, returned_at: nil)

        expect(described_class.returned).to contain_exactly(returned_borrowing)
      end
    end
  end

  describe ".create_with_lock!" do
    let(:user) { create(:user) }
    let(:book) { create(:book, total_copies: 2) }

    it "creates a borrowing and returns it" do
      borrowing = described_class.create_with_lock!(user: user, book_id: book.id, due_at: 7.days.from_now)

      expect(borrowing).to be_persisted
      expect(borrowing.user).to eq(user)
      expect(borrowing.book).to eq(book)
      expect(borrowing.returned_at).to be_nil
    end

    it "locks the book row to prevent over-borrowing under concurrency" do
      borrowing = described_class.create_with_lock!(user: user, book_id: book.id, due_at: 7.days.from_now)

      expect(borrowing).to be_persisted
      expect(book.reload.active_borrowings.count).to eq(1)
    end

    it "raises RecordInvalid when book is not available" do
      book.update!(total_copies: 1)
      create(:borrowing, book: book, user: create(:user), returned_at: nil)

      expect {
        described_class.create_with_lock!(user: user, book_id: book.id, due_at: 7.days.from_now)
      }.to raise_error(ActiveRecord::RecordInvalid)
    end
  end

  describe "#active?" do
    it "returns true when returned_at is nil" do
      borrowing = build(:borrowing, returned_at: nil)
      expect(borrowing.active?).to be true
    end

    it "returns false when returned_at is set" do
      borrowing = build(:borrowing, :returned)
      expect(borrowing.active?).to be false
    end
  end

  describe "#overdue?" do
    it "returns true when active and due_at is in the past" do
      borrowing = build(:borrowing, due_at: 2.days.ago, returned_at: nil)
      expect(borrowing.overdue?).to be true
    end

    it "returns false when due_at is in the future" do
      borrowing = build(:borrowing, due_at: 1.week.from_now, returned_at: nil)
      expect(borrowing.overdue?).to be false
    end

    it "returns false when already returned" do
      borrowing = build(:borrowing, :returned, due_at: 2.days.ago)
      expect(borrowing.overdue?).to be false
    end
  end

  describe "#days_overdue" do
    it "returns 0 when not overdue" do
      borrowing = build(:borrowing, due_at: 1.week.from_now, returned_at: nil)
      expect(borrowing.days_overdue).to eq(0)
    end

    it "returns number of days past due when overdue" do
      borrowing = build(:borrowing, due_at: 3.days.ago, returned_at: nil)
      expect(borrowing.days_overdue).to eq(3)
    end
  end

  describe "#return!" do
    it "sets returned_at to current time when active" do
      borrowing = create(:borrowing, returned_at: nil)

      result = borrowing.return!

      expect(result).to eq(borrowing)
      expect(borrowing.reload.returned_at).to be_present
    end

    it "returns self without changing when already returned" do
      returned_at = 1.day.ago
      borrowing = create(:borrowing, :returned, returned_at: returned_at)

      result = borrowing.return!

      expect(result).to eq(borrowing)
      expect(borrowing.reload.returned_at).to be_within(1.second).of(returned_at)
    end
  end

  describe "factory" do
    it "builds a valid borrowing" do
      expect(build(:borrowing)).to be_valid
    end

    it "creates a valid borrowing" do
      expect(create(:borrowing)).to be_persisted
    end
  end
end
