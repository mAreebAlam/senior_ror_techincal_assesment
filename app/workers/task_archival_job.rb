# frozen_string_literal: true

class TaskArchivalJob
  include Sidekiq::Job

  sidekiq_options queue: :low_priority, retry: 3

  def perform
    # Archive completed tasks older than 30 days
    cutoff_date = 30.days.ago
    tasks = Task.where(status: :completed)
                .where('completed_at < ?', cutoff_date)
                .where.not(status: :archived)

    archived_count = 0
    tasks.find_each do |task|
      task.update(status: :archived)
      archived_count += 1
    end

    Rails.logger.info("Task Archival Job: Archived #{archived_count} tasks")
  end
end

