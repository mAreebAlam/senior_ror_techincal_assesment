# frozen_string_literal: true

module Api
  module V2
    class TasksController < BaseController
      # V2 demonstrates versioning with camelCase response format
      # This is a simplified version - in production, you'd want to share more logic
      
      before_action :set_task, only: [:show]

      def index
        authorize Task
        tasks = policy_scope(Task)
                .includes(:creator, :assignee)
                .order(created_at: :desc)
                .page(params[:page])
                .per(params[:per_page] || 20)
        
        render json: {
          data: V2::TaskSerializer.new(tasks).serializable_hash,
          meta: {
            page: params[:page] || 1,
            perPage: params[:per_page] || 20, # camelCase in V2
            total: tasks.total_count
          }
        }
      end

      def show
        authorize @task
        render json: {
          data: V2::TaskSerializer.new(@task, include: [:comments, :creator, :assignee]).serializable_hash
        }
      end

      private

      def set_task
        @task = Task.find(params[:id])
      end
    end
  end
end

