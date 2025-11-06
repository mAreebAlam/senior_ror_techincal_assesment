# frozen_string_literal: true

module Api
  module V1
    class TasksController < BaseController
      before_action :set_task, only: [:show, :update, :destroy, :assign, :complete, :export]

      def index
        authorize Task
        tasks = policy_scope(Task)
                .includes(:creator, :assignee)
                .order(created_at: :desc)
        
        # Filtering
        tasks = tasks.by_status(params[:status]) if params[:status].present?
        tasks = tasks.by_priority(params[:priority]) if params[:priority].present?
        tasks = tasks.assigned_to(User.find(params[:assignee_id])) if params[:assignee_id].present?
        tasks = tasks.created_by(User.find(params[:creator_id])) if params[:creator_id].present?
        
        # Sorting
        case params[:sort]
        when 'due_date'
          tasks = tasks.order(due_date: :asc)
        when 'priority'
          tasks = tasks.order(priority: :desc)
        end

        tasks = tasks.page(params[:page]).per(params[:per_page] || 20)
        
        render json: {
          data: TaskSerializer.new(tasks).serializable_hash,
          meta: {
            page: params[:page] || 1,
            per_page: params[:per_page] || 20,
            total: tasks.total_count
          }
        }
      end

      def show
        authorize @task
        render json: {
          data: TaskSerializer.new(@task, include: [:comments, :creator, :assignee]).serializable_hash
        }
      end

      def create
        authorize Task
        result = TaskCreationService.call(user: current_user, params: task_params)

        if result.success?
          render json: {
            data: TaskSerializer.new(result.data).serializable_hash
          }, status: :created
        else
          render json: {
            error: {
              code: 'VALIDATION_ERROR',
              message: 'Task creation failed',
              details: result.errors
            }
          }, status: :unprocessable_entity
        end
      end

      def update
        authorize @task
        
        if @task.update(task_params)
          render json: {
            data: TaskSerializer.new(@task).serializable_hash
          }
        else
          render json: {
            error: {
              code: 'VALIDATION_ERROR',
              message: 'Task update failed',
              details: @task.errors.full_messages
            }
          }, status: :unprocessable_entity
        end
      end

      def destroy
        authorize @task
        @task.destroy
        
        render json: {
          data: {
            message: 'Task deleted successfully'
          }
        }, status: :ok
      end

      def assign
        authorize @task, :assign?
        assignee = User.find(params[:assignee_id])
        
        result = TaskAssignmentService.call(
          task: @task,
          assignee: assignee,
          assigned_by: current_user
        )

        if result.success?
          render json: {
            data: TaskSerializer.new(result.data).serializable_hash
          }
        else
          render json: {
            error: {
              code: 'ASSIGNMENT_ERROR',
              message: 'Task assignment failed',
              details: result.errors
            }
          }, status: :unprocessable_entity
        end
      end

      def complete
        authorize @task, :complete?
        result = TaskCompletionService.call(task: @task, user: current_user)

        if result.success?
          render json: {
            data: TaskSerializer.new(result.data).serializable_hash
          }
        else
          render json: {
            error: {
              code: 'COMPLETION_ERROR',
              message: 'Task completion failed',
              details: result.errors
            }
          }, status: :unprocessable_entity
        end
      end

      def dashboard
        authorize Task, :dashboard?
        
        # Optimized queries with eager loading
        tasks = Task.includes(:creator, :assignee)
        
        stats = {
          total_by_status: tasks.group(:status).count,
          overdue_count: tasks.overdue.count,
          assigned_incomplete: current_user.assigned_tasks
                                            .where.not(status: [:completed, :archived])
                                            .includes(:creator)
                                            .limit(10),
          recent_activity: tasks.recent
                                .includes(:creator, :assignee)
                                .limit(10)
        }
        
        render json: {
          data: {
            total_by_status: stats[:total_by_status],
            overdue_count: stats[:overdue_count],
            assigned_incomplete: TaskSerializer.new(stats[:assigned_incomplete]).serializable_hash,
            recent_activity: TaskSerializer.new(stats[:recent_activity]).serializable_hash
          }
        }
      end

      def overdue
        authorize Task, :overdue?
        tasks = policy_scope(Task).overdue.includes(:creator, :assignee)
        
        render json: {
          data: TaskSerializer.new(tasks).serializable_hash
        }
      end

      def export
        authorize @task, :export?
        DataExportJob.perform_async(current_user.id)
        
        render json: {
          data: {
            message: 'Export job queued. You will receive an email when ready.'
          }
        }, status: :accepted
      end

      private

      def set_task
        @task = Task.find(params[:id])
      end

      def task_params
        params.permit(:title, :description, :status, :priority, :due_date, :assignee_id)
      end
    end
  end
end

