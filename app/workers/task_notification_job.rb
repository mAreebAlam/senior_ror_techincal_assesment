# frozen_string_literal: true

class TaskNotificationJob
  include Sidekiq::Job

  sidekiq_options queue: :default, retry: 3

  def perform(task_id, event_type)
    task = Task.find_by(id: task_id)
    return unless task

    case event_type
    when 'created'
      send_creation_notification(task)
    when 'assigned'
      send_assignment_notification(task)
    when 'completed'
      send_completion_notification(task)
    end
  end

  private

  def send_creation_notification(task)
    return unless task.assignee

    # In a real application, this would send an email
    # For now, we'll just log it
    Rails.logger.info("Task Notification: Task '#{task.title}' created and assigned to #{task.assignee.email}")
    
    # Example email sending (uncomment when mailer is configured):
    # TaskMailer.task_created(task).deliver_now
  end

  def send_assignment_notification(task)
    return unless task.assignee

    Rails.logger.info("Task Notification: Task '#{task.title}' assigned to #{task.assignee.email}")
    # TaskMailer.task_assigned(task).deliver_now
  end

  def send_completion_notification(task)
    return unless task.creator

    Rails.logger.info("Task Notification: Task '#{task.title}' completed. Notifying creator #{task.creator.email}")
    # TaskMailer.task_completed(task).deliver_now
  end
end

