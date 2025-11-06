# frozen_string_literal: true

class CommentPolicy < ApplicationPolicy
  def create?
    # Anyone who can view the task can comment
    TaskPolicy.new(user, record.task).show?
  end

  def destroy?
    # Users can delete their own comments, admins can delete any
    user.admin? || record.user_id == user.id
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      # Comments are scoped through their tasks
      scope.all
    end
  end
end

