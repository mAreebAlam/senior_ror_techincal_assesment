# frozen_string_literal: true

class TaskCompletionService < BaseService
  def initialize(task:, user:)
    super()
    @task = task
    @user = user
  end

  private

  attr_reader :task, :user

  def execute
    if task.completed?
      failure!(['Task is already completed'])
      return
    end

    if task.update(status: :completed, completed_at: Time.current)
      enqueue_notification
      success!(task)
    else
      failure!(task.errors.full_messages)
    end
  end

  def enqueue_notification
    # Notify the creator if they are different from the user completing
    if task.creator_id != user.id
      TaskNotificationJob.perform_async(task.id, 'completed')
    end
  end
end

