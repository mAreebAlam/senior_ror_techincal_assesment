# frozen_string_literal: true

class TaskPolicy < ApplicationPolicy
  # All roles can create tasks
  def create?
    true
  end

  # Admin can view all tasks
  # Manager can view all tasks
  # Member can only view their own tasks (created or assigned)
  def show?
    user.admin? || user.manager? || task_belongs_to_user?
  end

  # Admin can edit any task
  # Manager can edit any task
  # Member can only edit their own tasks
  def update?
    user.admin? || (user.manager? && !record.archived?) || (user.member? && task_belongs_to_user?)
  end

  # Admin can delete any task
  # Manager cannot delete tasks
  # Member cannot delete tasks
  def destroy?
    user.admin?
  end

  # Admin can assign tasks
  # Manager can assign tasks
  # Member cannot assign tasks
  def assign?
    user.admin? || user.manager?
  end

  # All roles can complete tasks they have access to
  def complete?
    show?
  end

  # All roles can view dashboard
  def dashboard?
    true
  end

  # All roles can view overdue tasks (filtered by scope)
  def overdue?
    true
  end

  # All roles can export their own tasks
  def export?
    true
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.admin? || user.manager?
        scope.all
      else
        # Members can only see tasks they created or are assigned to
        scope.where(creator_id: user.id).or(scope.where(assignee_id: user.id))
      end
    end
  end

  private

  def task_belongs_to_user?
    record.creator_id == user.id || record.assignee_id == user.id
  end
end

