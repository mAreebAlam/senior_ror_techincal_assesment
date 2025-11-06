# frozen_string_literal: true

class TaskAssignmentService < BaseService
  def initialize(task:, assignee:, assigned_by:)
    super()
    @task = task
    @assignee = assignee
    @assigned_by = assigned_by
  end

  private

  attr_reader :task, :assignee, :assigned_by

  def execute
    validate_authorization
    validate_assignee
    return if result.failure?

    if task.update(assignee: assignee)
      enqueue_notification
      success!(task)
    else
      failure!(task.errors.full_messages)
    end
  end

  def validate_authorization
    unless assigned_by.admin? || assigned_by.manager?
      failure!(['You are not authorized to assign tasks'])
    end
  end

  def validate_assignee
    unless assignee.present?
      failure!(['Assignee is required'])
    end
  end

  def enqueue_notification
    TaskNotificationJob.perform_async(task.id, 'assigned')
  end
end

