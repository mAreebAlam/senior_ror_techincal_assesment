# frozen_string_literal: true

class TaskCreationService < BaseService
  def initialize(user:, params:)
    super()
    @user = user
    @params = params
  end

  private

  attr_reader :user, :params

  def execute
    task = build_task
    if task.save
      enqueue_notification(task)
      success!(task)
    else
      failure!(task.errors.full_messages)
    end
  end

  def build_task
    task = user.created_tasks.build(task_params)
    task.status ||= :pending
    task
  end

  def task_params
    params.permit(:title, :description, :status, :priority, :due_date, :assignee_id)
  end

  def enqueue_notification(task)
    return unless task.assignee_id.present?

    TaskNotificationJob.perform_async(task.id, 'created')
  end
end

