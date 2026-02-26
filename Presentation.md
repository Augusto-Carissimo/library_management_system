**Library Management System**

Technical Interview --- Development Thought Process

*Full-Stack Project: React · Ruby on Rails · PostgreSQL*

**User Story**

As a small public library, we need a digital system to manage our book
catalog and lending process. Librarians should be able to add, edit, and
remove books, while members can browse the catalog and borrow available
titles. Both roles need a personalized dashboard --- librarians want an
operational overview (total books, active loans, overdue members), while
members want to see their current loans and due dates at a glance. The
system must handle edge cases like concurrent borrowing requests or a
member attempting to borrow a title they already hold.

**Phase 1 --- Foundation & Infrastructure**

**Feb 23 · Commit: Init scaffold and docker-compose deploy**

My first instinct before writing a single line of application code was
to get the infrastructure right. A broken or inconsistent dev
environment creates compounding friction throughout the entire project,
so I invested time here upfront.

I chose a monorepo structure with a clear separation between the React
frontend (app/) and the Rails API backend (api/). Containerising both
services with Docker from day one meant there would be no
environment-specific bugs and any reviewer could spin up the full stack
with a single command. PostgreSQL 16 (Alpine) was selected for its
reliability and because later features --- full-text search, row-level
locking --- would take advantage of its advanced capabilities.

Key decisions at this stage:

-   Rails in \--api mode to keep the backend lean --- no view layer, no
    asset pipeline overhead.

-   Vite as the React build in TypeScript support out of the box.

-   Environment variables abstracted into a .env file, so secrets never
    touch source control.

-   A shared Docker network so services can resolve each other by
    container name.

*This foundation meant every subsequent commit could focus purely on
product logic without revisiting setup concerns.*

**Phase 2 --- Authentication & Role System**

**Feb 24 (early) · Commit: Rails Devise login + React basic login form +
RSpec setup**

Authentication is a cross-cutting concern that touches nearly every
other feature, so it had to come second. I used Devise because it
provides a battle-tested, configurable auth layer for Rails --- token
management, password hashing, and session handling are all solved
problems I did not want to re-implement.

Critically, I also set up RSpec at this stage. Test infrastructure is
harder to retrofit than to set up early, and having it in place from the
start meant every subsequent feature could be driven or validated by
tests. The role system (member vs librarian) was baked directly into the
User model here, as a simple enum, which would become the cornerstone of
all authorization logic going forward.

**Phase 3 --- Book Catalog with Full-Text Search**

**Feb 24 · Commits: Book model + pg_trgm, BooksController with search &
pagination**

With auth in place, I moved to the core data model: books. Rather than a
naive LIKE query, I immediately reached for pg_search and PostgreSQL\'s
pg_trgm extension. This was a deliberate architectural choice.

The search scope was configured with weighted columns --- title carries
the most weight (A), followed by author (B) and genre (C) --- and
trigram matching with a 0.2 threshold, which handles partial matches and
minor typos. GIN indexes on all three columns ensure the search stays
fast even as the catalog grows.

The controller was kept thin by design:

-   All query logic lives in a dedicated use case (Books::IndexBooks),
    following clean architecture principles.

-   Kaminari handles pagination cleanly, returning a meta object
    alongside the data array.

-   Filtering by genre and free-text search q compose naturally without
    complex conditionals.

*This separation of concerns paid off immediately --- the controller
action became a few lines of delegation, and the use case could be
tested in isolation without spinning up the full Rails stack.*

**Phase 4 --- Borrowing System & Concurrency**

**Feb 24 · Commit: Borrowing functionality for member role + specs**

This was the most technically demanding feature and the one I thought
through most carefully before writing code. A borrowing system has two
classes of bugs that are especially hard to debug in production: data
integrity violations and race conditions. I designed the model to
prevent both at the schema level, not just the application level.

**Data Integrity**

Compound indexes on \[:book_id, :returned_at\] and \[:user_id, :book_id,
:returned_at\] enforce query patterns and prevent the database from
scanning full tables on the most common lookups. Two model-level
validations guard business rules: a book cannot be borrowed if
copies_available is zero, and a member cannot hold two active borrowings
for the same title.

**Race Condition Protection**

The most interesting engineering decision here was
Borrowing.create_with_lock!. Without it, two concurrent requests could
both read copies_available \> 0 and both succeed, over-borrowing the
last copy. The solution wraps the entire create flow in a transaction
and calls book.lock! (a SELECT FOR UPDATE) before checking availability.
This serialises access at the database level, not the application level
--- the correct approach for a multi-process Rails environment.

**Model Design**

Named scopes (active, overdue, returned, due_today) were added to the
Borrowing model rather than scattering WHERE clauses through use cases.
This keeps query intent readable and composable. Instance methods like
return!, overdue?, and days_overdue encapsulate state transitions close
to the data.

**Phase 5 --- Librarian Book Management**

**Feb 24 · Commit: Book create, edit and delete for librarians**

With the read path and borrowing system working, I extended the Books
resource to cover the full CRUD lifecycle for librarians. Authorization
was straightforward given the role enum already on User --- each use
case simply checks current_user.role before proceeding.

Each operation (Books::CreateBook, Books::UpdateBook, Books::DeleteBook)
was implemented as a separate use case, keeping each class small and
single-purpose. This also makes it trivial to add different
authorization policies per operation in the future --- for example, a
senior librarian role that can delete but not create.

**Phase 6 --- Dashboard Endpoints**

**Feb 25 · Commit: Borrowing dashboard based on user role + specs**

The dashboard requirement was a good test of the clean architecture
pattern I had been applying throughout. A single GET /api/v1/dashboard
endpoint returns completely different payloads depending on the
caller\'s role --- this is a singular resource (no :id) that acts as a
role-aware aggregation layer.

Two dedicated use cases handle each path:

-   Dashboard::GetLibrarianDashboard aggregates across the entire
    dataset: total book copies in circulation, active borrowing counts,
    due-today counts, and a joined list of overdue members with
    days_overdue calculated.

-   Dashboard::GetMemberDashboard scopes entirely to the requesting
    user\'s borrowings, partitioned into active, overdue, and returned
    groups. uses includes(:book) on every query to eliminate N+1 queries
    --- important since this endpoint is hit on every dashboard load.

*The due_today scope required a precise date range query (start-of-day
to end-of-day) rather than a date comparison, to correctly handle the
timezone-aware datetime column. A small detail, but the kind that causes
silent bugs in production.*

**Phase 7 --- React Frontend**

**Feb 26 · Commits: Books grid with search + dark mode, Dashboard grid**

The frontend was built last, once the API contract was stable. This
sequencing was intentional --- designing UI before the data layer is
settled often leads to rework when the API shape doesn\'t match
expectations.
The inspiration for the frontend style was Goodreads.

**Books View**

The Books view implements client-side filtering on top of the
server-side search from the API. The grid renders each book as a card
with role-aware actions: members see a Borrow / Borrowing toggle, while
librarians see Edit and Delete. Edit opens an inline modal with a
pre-populated form; Delete shows a confirmation step before committing
--- both standard UX patterns that prevent accidental actions.

**Dashboard View**

The Dashboard view is the centrepiece of the member and librarian
experiences. Overdue items are highlighted visually, drawing immediate
attention to anything requiring action. The librarian view surfaces the
operational stats (total books, total borrowed, due today) as summary
cards above the overdue members list --- information hierarchy that
matches real-world workflow.

**Reflection --- Key Architectural Decisions**

Looking back at the git history, a few themes run consistently through
every phase:

-   Clean architecture throughout: controllers delegate to use cases,
    use cases own business logic, models own data integrity. This kept
    every layer testable in isolation.

-   Database as the last line of defence: indexes, transactions, and
    row-level locks were not afterthoughts --- they were designed in at
    the same time as the application logic.

-   Role-based design from the start: the member/librarian distinction
    influenced every endpoint, every use case, and every UI component.
    Building it into the User model early meant authorization never felt
    bolted on.

-   Test infrastructure early: RSpec was set up before any business
    features, which meant every feature shipped with a spec and
    regressions were caught immediately.

-   Sequencing: infrastructure → auth → data models → business logic →
    API → frontend. Each layer built on a stable foundation, minimising
    rework.