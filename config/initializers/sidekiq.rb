# frozen_string_literal: true

redis_url = ENV.fetch('REDIS_URL', 'redis://localhost:6379/0')

Sidekiq.configure_server do |config|
  config.redis = { url: redis_url }
  config.queues = %w[default notifications exports low_priority]
end

Sidekiq.configure_client do |config|
  config.redis = { url: redis_url }
end

# Schedule cron jobs (only if Redis is available)
begin
  require 'sidekiq-cron'
  
  # Only create cron jobs if they don't already exist
  unless Sidekiq::Cron::Job.find('Task Reminder Job - daily')
    Sidekiq::Cron::Job.create(
      name: 'Task Reminder Job - daily',
      cron: '0 9 * * *', # Run daily at 9 AM
      class: 'TaskReminderJob',
      queue: 'notifications'
    )
  end

  unless Sidekiq::Cron::Job.find('Task Archival Job - weekly')
    Sidekiq::Cron::Job.create(
      name: 'Task Archival Job - weekly',
      cron: '0 2 * * 0', # Run weekly on Sunday at 2 AM
      class: 'TaskArchivalJob',
      queue: 'low_priority'
    )
  end
rescue => e
  Rails.logger.warn "Sidekiq cron jobs not configured: #{e.message}"
end

