# Task Management System API

A production-ready Ruby on Rails RESTful API for task management with role-based access control, background job processing, and comprehensive features.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Setup Instructions](#setup-instructions)
- [Database Schema](#database-schema)
- [API Documentation](#api-documentation)
- [Architecture Decisions](#architecture-decisions)
- [Testing](#testing)
- [Background Jobs](#background-jobs)
- [Environment Variables](#environment-variables)

## Overview

This application provides a complete task management system with:
- User authentication using Devise with API token support
- Role-based access control (Admin, Manager, Member) using Pundit
- RESTful API with versioning (v1 and v2)
- Background job processing with Sidekiq
- Service objects for business logic
- Optimized database queries with proper indexing
- Comprehensive error handling

## Features

### Authentication & Authorization
- Token-based API authentication
- Three user roles: Admin, Manager, Member
- Granular permissions per role
- Policy-based authorization with Pundit

### Task Management
- Create, read, update, delete tasks
- Task assignment
- Task completion tracking
- Task filtering and sorting
- Dashboard with statistics
- Overdue task tracking

### Background Processing
- Email notifications (task creation, assignment, completion)
- Daily task reminders
- Weekly task archival
- Data export to CSV

### API Features
- RESTful API design
- API versioning (v1 and v2)
- Pagination support
- Filtering and sorting
- JSON API serialization
- CORS support

## Tech Stack

- **Ruby**: 3.2+
- **Rails**: 8.0+
- **Database**: SQLite (development/test)
- **Authentication**: Devise
- **Authorization**: Pundit
- **Background Jobs**: Sidekiq
- **Serialization**: JSONAPI::Serializer
- **Pagination**: Kaminari

## Setup Instructions

### Prerequisites

- Ruby 3.2+ installed
- Rails 8.0+ installed
- Redis (for Sidekiq) - optional for development
- Bundler gem

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd senior_ror_technical_assessment
   ```

2. **Install dependencies**
   ```bash
   bundle install
   ```

3. **Set up the database**
   ```bash
   rails db:create
   rails db:migrate
   rails db:seed
   ```

4. **Start Redis** (required for Sidekiq)
   ```bash
   # macOS
   brew services start redis
   
   # Linux
   sudo systemctl start redis
   
   # Or run redis-server
   ```

5. **Start the Rails server**
   ```bash
   rails server
   ```

6. **Start Sidekiq** (in a separate terminal)
   ```bash
   bundle exec sidekiq
   ```

The API will be available at `http://localhost:3000`

## Database Schema

### Users Table
- `id` (integer, primary key)
- `email` (string, unique, indexed)
- `encrypted_password` (string)
- `first_name` (string)
- `last_name` (string)
- `role` (integer, enum: member=0, manager=1, admin=2, indexed)
- `authentication_token` (string, unique, indexed)
- `reset_password_token` (string, unique, indexed)
- `reset_password_sent_at` (datetime)
- `remember_created_at` (datetime)
- `created_at` (datetime)
- `updated_at` (datetime)

### Tasks Table
- `id` (integer, primary key)
- `title` (string, required)
- `description` (text)
- `status` (integer, enum: pending=0, in_progress=1, completed=2, archived=3, indexed)
- `priority` (integer, enum: low=0, medium=1, high=2, urgent=3, indexed)
- `due_date` (datetime, indexed)
- `creator_id` (integer, foreign key to users, indexed)
- `assignee_id` (integer, foreign key to users, nullable, indexed)
- `completed_at` (datetime, indexed)
- `created_at` (datetime)
- `updated_at` (datetime)

**Indexes:**
- `status`
- `priority`
- `due_date`
- `completed_at`
- `[status, priority]` (composite)
- `[assignee_id, status]` (composite)

### Comments Table
- `id` (integer, primary key)
- `content` (text, required)
- `task_id` (integer, foreign key to tasks, indexed)
- `user_id` (integer, foreign key to users, indexed)
- `created_at` (datetime, indexed)
- `updated_at` (datetime)

## API Documentation

### Base URL
```
http://localhost:3000/api/v1
```

### Authentication

All API requests (except auth endpoints) require authentication via token in the Authorization header:

```
Authorization: Bearer <authentication_token>
```

### Authentication Endpoints

#### Sign Up
```bash
POST /api/v1/auth/signup
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123",
  "first_name": "John",
  "last_name": "Doe",
  "role": "member"
}
```

#### Login
```bash
POST /api/v1/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123"
}

Response:
{
  "data": {
    "user": { ... },
    "token": "authentication_token_here"
  }
}
```

#### Logout
```bash
POST /api/v1/auth/logout
Authorization: Bearer <token>
```

#### Password Reset
```bash
POST /api/v1/auth/password/reset
Content-Type: application/json

{
  "email": "user@example.com"
}
```

### User Endpoints

#### List Users (Admin/Manager only)
```bash
GET /api/v1/users?page=1&per_page=20
Authorization: Bearer <token>
```

#### Show User
```bash
GET /api/v1/users/:id
Authorization: Bearer <token>
```

#### Update User
```bash
PATCH /api/v1/users/:id
Authorization: Bearer <token>
Content-Type: application/json

{
  "first_name": "Jane",
  "last_name": "Smith"
}
```

#### Delete User (Admin only)
```bash
DELETE /api/v1/users/:id
Authorization: Bearer <token>
```

### Task Endpoints

#### List Tasks
```bash
GET /api/v1/tasks?status=pending&priority=high&page=1&per_page=20&sort=due_date
Authorization: Bearer <token>

Query Parameters:
- status: pending, in_progress, completed, archived
- priority: low, medium, high, urgent
- assignee_id: Filter by assignee
- creator_id: Filter by creator
- sort: due_date, priority
- page: Page number
- per_page: Items per page
```

#### Show Task
```bash
GET /api/v1/tasks/:id
Authorization: Bearer <token>
```

#### Create Task
```bash
POST /api/v1/tasks
Authorization: Bearer <token>
Content-Type: application/json

{
  "title": "Complete project",
  "description": "Finish the task management API",
  "status": "pending",
  "priority": "high",
  "due_date": "2025-11-10T12:00:00Z",
  "assignee_id": 2
}
```

#### Update Task
```bash
PATCH /api/v1/tasks/:id
Authorization: Bearer <token>
Content-Type: application/json

{
  "status": "in_progress",
  "priority": "urgent"
}
```

#### Delete Task (Admin only)
```bash
DELETE /api/v1/tasks/:id
Authorization: Bearer <token>
```

#### Assign Task (Admin/Manager only)
```bash
POST /api/v1/tasks/:id/assign
Authorization: Bearer <token>
Content-Type: application/json

{
  "assignee_id": 3
}
```

#### Complete Task
```bash
POST /api/v1/tasks/:id/complete
Authorization: Bearer <token>
```

#### Dashboard
```bash
GET /api/v1/tasks/dashboard
Authorization: Bearer <token>

Response:
{
  "data": {
    "total_by_status": {
      "pending": 5,
      "in_progress": 3,
      "completed": 10,
      "archived": 2
    },
    "overdue_count": 2,
    "assigned_incomplete": [...],
    "recent_activity": [...]
  }
}
```

#### Overdue Tasks
```bash
GET /api/v1/tasks/overdue
Authorization: Bearer <token>
```

#### Export Tasks
```bash
POST /api/v1/tasks/:id/export
Authorization: Bearer <token>
```

### Comment Endpoints

#### List Comments
```bash
GET /api/v1/tasks/:task_id/comments
Authorization: Bearer <token>
```

#### Create Comment
```bash
POST /api/v1/tasks/:task_id/comments
Authorization: Bearer <token>
Content-Type: application/json

{
  "content": "This is a comment"
}
```

#### Delete Comment
```bash
DELETE /api/v1/tasks/:task_id/comments/:id
Authorization: Bearer <token>
```

### API Version 2

V2 demonstrates versioning with camelCase response format:

```bash
GET /api/v2/tasks
Authorization: Bearer <token>
```

### Error Responses

All errors follow this format:

```json
{
  "error": {
    "code": "ERROR_CODE",
    "message": "Human-readable error message",
    "details": []
  }
}
```

Common error codes:
- `UNAUTHORIZED`: Authentication required
- `FORBIDDEN`: Not authorized to perform action
- `NOT_FOUND`: Resource not found
- `VALIDATION_ERROR`: Validation failed

## Architecture Decisions

### Service Objects

Service objects encapsulate complex business logic following the Command Pattern:

- **TaskCreationService**: Handles task creation, validation, and notification
- **TaskCompletionService**: Manages task completion and related updates
- **TaskAssignmentService**: Handles task assignment with authorization checks

Each service returns a consistent `ServiceResult` object with `success?`, `data`, and `errors`.

### Authorization Strategy

Pundit policies are used for authorization:
- **UserPolicy**: Controls user access (admin/manager can view all, members only themselves)
- **TaskPolicy**: Controls task access based on role and ownership
- **CommentPolicy**: Controls comment access through task permissions

Policy scopes filter records based on user role.

### Query Optimization

- Eager loading with `includes` to prevent N+1 queries
- Database indexes on frequently queried fields
- Composite indexes for common query patterns
- Use of `find_each` for batch processing
- Scopes for reusable query patterns

### API Versioning

URL path versioning is used (`/api/v1`, `/api/v2`):
- V1: snake_case responses
- V2: camelCase responses (demonstrates breaking change)

### Background Jobs

Sidekiq is configured with multiple queues:
- `default`: General tasks
- `notifications`: Email notifications
- `exports`: Data export jobs
- `low_priority`: Archival and maintenance tasks

Cron jobs are scheduled using `sidekiq-cron`:
- Daily task reminders at 9 AM
- Weekly task archival on Sundays at 2 AM

## Testing

> **Note**: Testing setup is included but tests are not implemented as per requirements.

### Running Tests

```bash
# Run all tests
bundle exec rspec

# Run with coverage
COVERAGE=true bundle exec rspec
```

### Test Structure

- Model specs: `spec/models/`
- Policy specs: `spec/policies/`
- Service specs: `spec/services/`
- Request specs: `spec/requests/`
- Job specs: `spec/jobs/`

## Background Jobs

### TaskNotificationJob
- **Queue**: `default`
- **Retries**: 3
- **Purpose**: Send notifications when tasks are created, assigned, or completed

### TaskReminderJob
- **Queue**: `notifications`
- **Retries**: 5
- **Schedule**: Daily at 9 AM
- **Purpose**: Send reminders for tasks due in 24 hours

### TaskArchivalJob
- **Queue**: `low_priority`
- **Retries**: 3
- **Schedule**: Weekly on Sunday at 2 AM
- **Purpose**: Archive completed tasks older than 30 days

### DataExportJob
- **Queue**: `exports`
- **Retries**: 2
- **Purpose**: Generate CSV export of user's tasks

## Environment Variables

Create a `.env` file (or use Rails credentials):

```bash
# Redis configuration
REDIS_URL=redis://localhost:6379/0

# Email configuration (for production)
SMTP_ADDRESS=smtp.example.com
SMTP_PORT=587
SMTP_USER_NAME=your_username
SMTP_PASSWORD=your_password
```

## Role Permissions

| Action | Admin | Manager | Member |
|--------|-------|---------|--------|
| Create Tasks | ✓ | ✓ | ✓ |
| Edit Own Tasks | ✓ | ✓ | ✓ |
| Edit Any Task | ✓ | ✓ | ✗ |
| Delete Any Task | ✓ | ✗ | ✗ |
| Assign Tasks | ✓ | ✓ | ✗ |
| View All Tasks | ✓ | ✓ | ✗ (own only) |

## Sample Data

After running `rails db:seed`, you'll have:
- 4 users (1 admin, 1 manager, 2 members)
- 20 tasks with various statuses
- 12 comments on various tasks

Sample user credentials:
- Admin: `admin@example.com` / `password123`
- Manager: `manager@example.com` / `password123`
- Member 1: `member1@example.com` / `password123`
- Member 2: `member2@example.com` / `password123`

## Development

### Console

```bash
rails console
```

### Database Console

```bash
rails dbconsole
```

### Routes

```bash
rails routes
```

## Production Considerations

1. **Database**: Switch to PostgreSQL for production
2. **Redis**: Ensure Redis is properly configured and monitored
3. **Sidekiq**: Set up Sidekiq monitoring (Sidekiq Web UI)
4. **Email**: Configure SMTP settings for email delivery
5. **CORS**: Update CORS settings to allow only specific origins
6. **Rate Limiting**: Configure Rack::Attack for production
7. **Logging**: Set up proper logging and monitoring
8. **Security**: Review and harden security settings

## License

This project is part of a technical assessment.

## Contact

For questions or issues, please contact the development team.
