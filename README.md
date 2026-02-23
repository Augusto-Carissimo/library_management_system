# Library Management System

A full-stack application with React frontend and Ruby on Rails API backend.

## Tech Stack

- **Frontend**: React + Vite + TypeScript (Node 20)
- **Backend**: Ruby on Rails 7.0.8 API (Ruby 3.2.2)
- **Database**: PostgreSQL 16 Alpine

## Prerequisites

- Docker
- Docker Compose

## Getting Started

1. Clone the repository:
```bash
git clone <repository-url>
cd library_management_system
```

2. Copy the environment file and configure if needed:
```bash
cp .env.example .env
```

3. Build and start all services:
```bash
docker-compose up --build
```

4. Access the applications:
   - Frontend: http://localhost:4000
   - Backend API: http://localhost:3000
   - Health check: http://localhost:3000/health

## Project Structure

```
.
├── app/                  # React Vite frontend
│   ├── src/
│   ├── Dockerfile
│   └── package.json
├── api/                  # Rails API backend
│   ├── app/
│   ├── config/
│   ├── entrypoints/
│   ├── Dockerfile
│   └── Gemfile
├── docker-compose.yml
└── .env
```

## Development

### Frontend (React + Vite)

The frontend runs on port 4000 with hot-reload enabled.

```bash
cd app
npm install
npm run dev
```

### Backend (Rails API)

The backend runs on port 3000.

```bash
cd api
bundle install
rails server -b 0.0.0.0
```

### Database

PostgreSQL runs on the default port 5432 inside the Docker network.

To run migrations:
```bash
docker-compose exec api rails db:migrate
```

To create a new migration:
```bash
docker-compose exec api rails generate migration MigrationName
```

## Docker Commands

```bash
# Start services
docker-compose up

# Start services in background
docker-compose up -d

# Stop services
docker-compose down

# Rebuild services
docker-compose up --build

# View logs
docker-compose logs -f

# Access Rails console
docker-compose exec api rails console

# Access database
docker-compose exec database psql -U postgres -d library_management_development
```

## Environment Variables

Configure these in your `.env` file:

- `POSTGRES_DB`: Database name
- `POSTGRES_USER`: Database user
- `POSTGRES_PASSWORD`: Database password
- `POSTGRES_HOST`: Database host (defaults to "database" service)
