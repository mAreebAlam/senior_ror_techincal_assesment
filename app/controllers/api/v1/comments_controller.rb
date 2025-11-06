# frozen_string_literal: true

module Api
  module V1
    class CommentsController < BaseController
      before_action :set_task

      def index
        comments = @task.comments.includes(:user).order(created_at: :desc)
        
        render json: {
          data: CommentSerializer.new(comments).serializable_hash
        }
      end

      def create
        comment = @task.comments.build(comment_params)
        comment.user = current_user

        if comment.save
          render json: {
            data: CommentSerializer.new(comment).serializable_hash
          }, status: :created
        else
          render json: {
            error: {
              code: 'VALIDATION_ERROR',
              message: 'Comment creation failed',
              details: comment.errors.full_messages
            }
          }, status: :unprocessable_entity
        end
      end

      def destroy
        @comment = @task.comments.find(params[:id])
        authorize @comment
        @comment.destroy
        
        render json: {
          data: {
            message: 'Comment deleted successfully'
          }
        }, status: :ok
      end

      private

      def set_task
        @task = Task.find(params[:task_id])
        authorize @task, :show?
      end

      def comment_params
        params.permit(:content)
      end
    end
  end
end

