class Task < ApplicationRecord
  # Enums
  enum status: { pending: 0, in_progress: 1, completed: 2, archived: 3 }
  enum priority: { low: 0, medium: 1, high: 2, urgent: 3 }

  # Associations
  belongs_to :creator, class_name: 'User'
  belongs_to :assignee, class_name: 'User', optional: true
  has_many :comments, dependent: :destroy

  # Validations
  validates :title, presence: true
  validates :status, presence: true
  validates :priority, presence: true
  validates :creator_id, presence: true

  # Callbacks
  before_validation :set_default_status, on: :create
  after_update :update_completed_at, if: :saved_change_to_status?

  # Scopes
  scope :by_status, ->(status) { where(status: status) }
  scope :by_priority, ->(priority) { where(priority: priority) }
  scope :overdue, -> { where('due_date < ? AND status NOT IN (?)', Time.current, [Task.statuses[:completed], Task.statuses[:archived]]) }
  scope :upcoming, ->(days = 7) { where('due_date BETWEEN ? AND ?', Time.current, days.days.from_now) }
  scope :completed_between, ->(start_date, end_date) { where(status: :completed).where(completed_at: start_date..end_date) }
  scope :assigned_to, ->(user) { where(assignee_id: user.id) }
  scope :created_by, ->(user) { where(creator_id: user.id) }
  scope :recent, -> { order(created_at: :desc) }
  scope :high_priority, -> { where(priority: [priorities[:high], priorities[:urgent]]) }

  # Instance methods
  def overdue?
    due_date.present? && due_date < Time.current && !completed? && !archived?
  end

  def complete!
    update(status: :completed, completed_at: Time.current)
  end

  private

  def set_default_status
    self.status ||= :pending
  end

  def update_completed_at
    if completed?
      self.completed_at ||= Time.current
    elsif completed_at.present? && !completed?
      self.completed_at = nil
    end
  end
end
