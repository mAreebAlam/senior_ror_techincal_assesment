# frozen_string_literal: true

module V2
  class TaskSerializer
    include JSONAPI::Serializer

    attributes :id, :title, :description, :status, :priority, :due_date, :completed_at, :created_at, :updated_at

    # V2 uses camelCase for attribute names
    attribute :dueDate do |task|
      task.due_date
    end

    attribute :completedAt do |task|
      task.completed_at
    end

    attribute :createdAt do |task|
      task.created_at
    end

    attribute :updatedAt do |task|
      task.updated_at
    end

    belongs_to :creator, serializer: V2::UserSerializer
    belongs_to :assignee, serializer: V2::UserSerializer, optional: true
    has_many :comments, serializer: V2::CommentSerializer, optional: true
  end
end

