class Comment < ApplicationRecord
  # Associations
  belongs_to :task
  belongs_to :user

  # Validations
  validates :content, presence: true
  validates :task_id, presence: true
  validates :user_id, presence: true
end
