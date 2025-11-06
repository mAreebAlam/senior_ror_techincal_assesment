# frozen_string_literal: true

module V2
  class CommentSerializer
    include JSONAPI::Serializer

    attributes :id, :content

    attribute :createdAt do |comment|
      comment.created_at
    end

    attribute :updatedAt do |comment|
      comment.updated_at
    end

    belongs_to :user, serializer: V2::UserSerializer
  end
end

