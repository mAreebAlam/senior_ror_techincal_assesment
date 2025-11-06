# frozen_string_literal: true

# Clear existing data
User.destroy_all
Task.destroy_all
Comment.destroy_all

puts "Creating users..."

# Create users with different roles
admin = User.create!(
  email: 'admin@example.com',
  password: 'password123',
  password_confirmation: 'password123',
  first_name: 'Admin',
  last_name: 'User',
  role: :admin
)

manager = User.create!(
  email: 'manager@example.com',
  password: 'password123',
  password_confirmation: 'password123',
  first_name: 'Manager',
  last_name: 'User',
  role: :manager
)

member1 = User.create!(
  email: 'member1@example.com',
  password: 'password123',
  password_confirmation: 'password123',
  first_name: 'Member',
  last_name: 'One',
  role: :member
)

member2 = User.create!(
  email: 'member2@example.com',
  password: 'password123',
  password_confirmation: 'password123',
  first_name: 'Member',
  last_name: 'Two',
  role: :member
)

puts "Created #{User.count} users"

puts "Creating tasks..."

# Create tasks with various statuses and priorities
tasks_data = [
  { title: 'Setup development environment', description: 'Configure Rails, database, and dependencies', status: :completed, priority: :high, creator: admin, assignee: member1, due_date: 5.days.ago },
  { title: 'Implement user authentication', description: 'Set up Devise with API token support', status: :completed, priority: :urgent, creator: admin, assignee: member1, due_date: 3.days.ago },
  { title: 'Create task management API', description: 'Build RESTful endpoints for tasks', status: :in_progress, priority: :high, creator: admin, assignee: member2, due_date: 2.days.from_now },
  { title: 'Add background job processing', description: 'Implement Sidekiq for async tasks', status: :in_progress, priority: :medium, creator: manager, assignee: member1, due_date: 1.day.from_now },
  { title: 'Write comprehensive tests', description: 'Achieve >90% code coverage with RSpec', status: :pending, priority: :high, creator: manager, assignee: member2, due_date: 5.days.from_now },
  { title: 'Optimize database queries', description: 'Prevent N+1 queries and add indexes', status: :pending, priority: :medium, creator: admin, assignee: member1, due_date: 3.days.from_now },
  { title: 'Create API documentation', description: 'Document all endpoints with examples', status: :pending, priority: :low, creator: manager, assignee: member2, due_date: 7.days.from_now },
  { title: 'Implement role-based access control', description: 'Set up Pundit policies for authorization', status: :completed, priority: :urgent, creator: admin, assignee: member1, due_date: 4.days.ago },
  { title: 'Add task filtering and sorting', description: 'Implement query parameters for filtering', status: :in_progress, priority: :medium, creator: manager, assignee: member1, due_date: 2.days.from_now },
  { title: 'Create dashboard endpoint', description: 'Build optimized dashboard with statistics', status: :pending, priority: :high, creator: admin, assignee: member2, due_date: 4.days.from_now },
  { title: 'Set up email notifications', description: 'Configure mailer for task notifications', status: :pending, priority: :low, creator: manager, assignee: member1, due_date: 6.days.from_now },
  { title: 'Implement task archiving', description: 'Archive completed tasks older than 30 days', status: :pending, priority: :low, creator: admin, assignee: member2, due_date: 8.days.from_now },
  { title: 'Add task comments feature', description: 'Allow users to comment on tasks', status: :completed, priority: :medium, creator: manager, assignee: member1, due_date: 1.day.ago },
  { title: 'Create service objects', description: 'Refactor business logic into service classes', status: :completed, priority: :high, creator: admin, assignee: member2, due_date: 2.days.ago },
  { title: 'Implement API versioning', description: 'Set up v1 and v2 API endpoints', status: :in_progress, priority: :medium, creator: manager, assignee: member1, due_date: 1.day.from_now },
  { title: 'Add pagination support', description: 'Implement pagination for list endpoints', status: :completed, priority: :medium, creator: admin, assignee: member2, due_date: 3.days.ago },
  { title: 'Configure CORS', description: 'Set up Cross-Origin Resource Sharing', status: :completed, priority: :low, creator: manager, assignee: member1, due_date: 5.days.ago },
  { title: 'Create seed data', description: 'Generate sample data for development', status: :completed, priority: :low, creator: admin, assignee: member2, due_date: 1.day.ago },
  { title: 'Write README documentation', description: 'Document setup and usage instructions', status: :pending, priority: :medium, creator: manager, assignee: member1, due_date: 3.days.from_now },
  { title: 'Review and refactor code', description: 'Code review and optimization', status: :pending, priority: :high, creator: admin, assignee: member2, due_date: 6.days.from_now }
]

tasks = tasks_data.map do |task_data|
  Task.create!(task_data)
end

# Set completed_at for completed tasks
Task.where(status: :completed).find_each do |task|
  task.update(completed_at: task.due_date || task.created_at)
end

puts "Created #{Task.count} tasks"

puts "Creating comments..."

# Add comments to various tasks
comments_data = [
  { task: tasks[0], user: member1, content: 'Great work on setting up the environment!' },
  { task: tasks[0], user: admin, content: 'Thanks! Ready to move forward.' },
  { task: tasks[2], user: member2, content: 'Working on the API endpoints now.' },
  { task: tasks[2], user: manager, content: 'Make sure to include proper error handling.' },
  { task: tasks[3], user: member1, content: 'Sidekiq is configured and ready.' },
  { task: tasks[4], user: member2, content: 'Starting to write test cases.' },
  { task: tasks[7], user: member1, content: 'Pundit policies are working well.' },
  { task: tasks[7], user: admin, content: 'Excellent implementation!' },
  { task: tasks[12], user: member1, content: 'Comments feature is complete.' },
  { task: tasks[12], user: manager, content: 'Good job on the nested routes.' },
  { task: tasks[13], user: member2, content: 'Service objects make the code cleaner.' },
  { task: tasks[15], user: member1, content: 'Pagination is working correctly.' }
]

comments_data.each do |comment_data|
  Comment.create!(comment_data)
end

puts "Created #{Comment.count} comments"

puts "\nSeed data created successfully!"
puts "\nSample users:"
puts "  Admin: #{admin.email} (password: password123) - Token: #{admin.authentication_token}"
puts "  Manager: #{manager.email} (password: password123) - Token: #{manager.authentication_token}"
puts "  Member 1: #{member1.email} (password: password123) - Token: #{member1.authentication_token}"
puts "  Member 2: #{member2.email} (password: password123) - Token: #{member2.authentication_token}"
