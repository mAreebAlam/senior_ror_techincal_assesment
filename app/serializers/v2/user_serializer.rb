# frozen_string_literal: true

module V2
  class UserSerializer
    include JSONAPI::Serializer

    attributes :id, :email, :first_name, :last_name, :role

    attribute :firstName do |user|
      user.first_name
    end

    attribute :lastName do |user|
      user.last_name
    end

    attribute :fullName do |user|
      user.full_name
    end

    attribute :createdAt do |user|
      user.created_at
    end

    attribute :updatedAt do |user|
      user.updated_at
    end
  end
end

