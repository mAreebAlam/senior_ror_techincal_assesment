# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  # Admin can view all users
  # Manager can view all users
  # Member can only view themselves
  def index?
    user.admin? || user.manager?
  end

  def show?
    user.admin? || user.manager? || record == user
  end

  def create?
    user.admin?
  end

  def update?
    user.admin? || record == user
  end

  def destroy?
    user.admin?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.admin? || user.manager?
        scope.all
      else
        scope.where(id: user.id)
      end
    end
  end
end

