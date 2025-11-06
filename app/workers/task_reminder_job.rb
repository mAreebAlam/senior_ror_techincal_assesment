# frozen_string_literal: true

class TaskReminderJob
  include Sidekiq::Job

  sidekiq_options queue: :notifications, retry: 5

  def perform
    # Find tasks due in 24 hours that are not completed
    due_tomorrow = 24.hours.from_now
    tasks = Task.where('due_date BETWEEN ? AND ?', Time.current, due_tomorrow)
                .where.not(status: [:completed, :archived])
                .includes(:assignee, :creator)

    tasks.find_each do |task|
      next unless task.assignee

      send_reminder(task)
    end

    Rails.logger.info("Task Reminder Job: Sent reminders for #{tasks.count} tasks")
  end

  private

  def send_reminder(task)
    Rails.logger.info("Task Reminder: Task '#{task.title}' is due soon. Reminding #{task.assignee.email}")
    # TaskMailer.task_reminder(task).deliver_now
  end
end

