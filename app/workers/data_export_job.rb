# frozen_string_literal: true

require 'csv'

class DataExportJob
  include Sidekiq::Job

  sidekiq_options queue: :exports, retry: 2

  def perform(user_id)
    user = User.find_by(id: user_id)
    return unless user

    # Get all tasks for the user (created or assigned)
    tasks = Task.where(creator_id: user.id)
                .or(Task.where(assignee_id: user.id))
                .includes(:creator, :assignee, :comments)
                .order(created_at: :desc)

    # Generate CSV
    csv_data = generate_csv(tasks)

    # In a real application, upload to S3 or similar and email the link
    # For now, we'll just log it
    file_path = Rails.root.join('tmp', "tasks_export_#{user.id}_#{Time.current.to_i}.csv")
    File.write(file_path, csv_data)

    Rails.logger.info("Data Export Job: Generated export for user #{user.email} at #{file_path}")
    
    # Example email sending:
    # UserMailer.export_ready(user, file_url).deliver_now
  end

  private

  def generate_csv(tasks)
    CSV.generate(headers: true) do |csv|
      csv << ['ID', 'Title', 'Description', 'Status', 'Priority', 'Due Date', 'Creator', 'Assignee', 'Created At', 'Comments Count']

      tasks.each do |task|
        csv << [
          task.id,
          task.title,
          task.description,
          task.status,
          task.priority,
          task.due_date&.strftime('%Y-%m-%d %H:%M:%S'),
          task.creator&.email,
          task.assignee&.email,
          task.created_at.strftime('%Y-%m-%d %H:%M:%S'),
          task.comments.count
        ]
      end
    end
  end
end

