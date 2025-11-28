# IndieGameStore API

A RESTful backend service for an independent game marketplace platform built with Ruby on Rails 8.

## Overview

The IndieGameStore API provides a complete marketplace platform for independent game developers and players. The system implements role-based access control (Admin, Developer, Gamer) with JWT authentication, soft deletion for data preservation, and comprehensive e-commerce functionality.

## Technology Stack

- **Framework**: Ruby on Rails 8.x
- **Database**: PostgreSQL 16
- **Containerization**: Docker with Docker Compose
- **Authentication**: JWT with HS256 signing
- **Background Jobs**: Solid Queue (uses PostgreSQL for job storage)
- **Ruby Version**: 3.3.0

## Prerequisites

- Docker
- Docker Compose

## Getting Started

### 1. Clone the Repository

```bash
git clone <repository-url>
cd indie-game-store-api
```

### 2. Environment Configuration

Copy the example environment file:

```bash
cp .env.example .env
```

Edit `.env` and update the values as needed (especially `JWT_SECRET_KEY` for production).

### 3. Build and Start Services

Build the Docker images:

```bash
docker-compose build
```

Start all services (Rails app + PostgreSQL):

```bash
docker-compose up
```

The API will be available at `http://localhost:3000`

To run in background:

```bash
docker-compose up -d
```

### 4. Database Setup

The database is automatically prepared on startup. If you need to manually run migrations:

```bash
docker-compose exec app rails db:migrate
```

To seed the database with sample data:

```bash
docker-compose exec app rails db:seed
```

## Docker Commands Reference

### Service Management

```bash
# Start all services
docker-compose up

# Start in background
docker-compose up -d

# Stop all services
docker-compose down

# View logs
docker-compose logs -f app

# Rebuild images
docker-compose build
```

### Rails Commands

```bash
# Rails console
docker-compose exec app rails console

# Run migrations
docker-compose exec app rails db:migrate

# Reset database
docker-compose exec app rails db:reset

# Run tests
docker-compose exec app bundle exec rspec

# Generate model/controller
docker-compose exec app rails generate model ModelName
```

### Bundle Commands

```bash
# Install gems (after adding to Gemfile)
docker-compose exec app bundle install

# Update gems
docker-compose exec app bundle update
```

## Project Structure

```
.
├── app/
│   ├── controllers/      # API controllers
│   ├── models/           # ActiveRecord models
│   ├── jobs/             # Background jobs
│   └── mailers/          # Email mailers
├── config/
│   ├── database.yml      # Database configuration
│   ├── routes.rb         # API routes
│   └── initializers/     # App initializers
├── db/
│   ├── migrate/          # Database migrations
│   └── seeds.rb          # Seed data
├── spec/                 # RSpec tests
├── Dockerfile.dev        # Development Docker image
├── docker-compose.yml    # Docker Compose configuration
└── .env.example          # Environment variables template
```

## Environment Variables

Required environment variables (see `.env.example`):

- `DATABASE_URL`: PostgreSQL connection string
- `RAILS_ENV`: Rails environment (development/test/production)
- `JWT_SECRET_KEY`: Secret key for JWT signing (CHANGE IN PRODUCTION!)
- `SMTP_ADDRESS`: SMTP server address
- `SMTP_PORT`: SMTP server port
- `SMTP_USERNAME`: SMTP username
- `SMTP_PASSWORD`: SMTP password
- `SMTP_DOMAIN`: Email domain

## Development

### Running Tests

```bash
# Run all tests
docker-compose exec app bundle exec rspec

# Run specific test file
docker-compose exec app bundle exec rspec spec/models/user_spec.rb

# Run property-based tests
docker-compose exec app bundle exec rspec spec/properties/
```

### Database Management

```bash
# Create database
docker-compose exec app rails db:create

# Run migrations
docker-compose exec app rails db:migrate

# Rollback migration
docker-compose exec app rails db:rollback

# Reset database (drop, create, migrate, seed)
docker-compose exec app rails db:reset
```

## API Documentation

Once the application is running, API documentation will be available at:

- Swagger UI: `http://localhost:3000/api-docs`

## Troubleshooting

### Port Already in Use

If port 3000 or 5432 is already in use, you can change the ports in `docker-compose.yml`:

```yaml
services:
  app:
    ports:
      - "3001:3000"  # Change 3001 to your preferred port
  db:
    ports:
      - "5433:5432"  # Change 5433 to your preferred port
```

### Database Connection Issues

If you encounter database connection issues:

1. Ensure PostgreSQL container is healthy:
   ```bash
   docker-compose ps
   ```

2. Check database logs:
   ```bash
   docker-compose logs db
   ```

3. Restart services:
   ```bash
   docker-compose down
   docker-compose up
   ```

### Rebuilding After Gemfile Changes

After adding or updating gems in the Gemfile:

```bash
docker-compose down
docker-compose build
docker-compose up
```

## License

[Your License Here]

## Contributing

[Your Contributing Guidelines Here]
