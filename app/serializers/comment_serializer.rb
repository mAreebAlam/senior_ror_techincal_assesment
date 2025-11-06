# frozen_string_literal: true

class CommentSerializer
  include JSONAPI::Serializer

  attributes :id, :content, :created_at, :updated_at

  belongs_to :user, serializer: UserSerializer
end

