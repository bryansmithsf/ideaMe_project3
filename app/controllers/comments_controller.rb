class CommentsController < ApplicationController
  before_action :require_login

  def create
    commentable = commentable_type.constantize.find(commentable_id)
    @comment = Comment.build_from(commentable, current_user.id, body)

    if @comment.save
      make_child_comment
      flash[:notice] = "Comment was successfully added."
    else
      flash[:error] = @comment.errors.full_messages.join(", ")
    end
    redirect_back fallback_location: commentable, status: :see_other
  end

  private

  COMMENTABLE_TYPES = %w[Idea].freeze

  def comment_params
    params.require(:comment).permit(:body, :commentable_id, :commentable_type, :comment_id)
  end

  def commentable_type
    type = comment_params[:commentable_type]
    raise ActionController::BadRequest, "Invalid commentable type" unless COMMENTABLE_TYPES.include?(type)

    type
  end

  def commentable_id
    comment_params[:commentable_id]
  end

  def comment_id
    comment_params[:comment_id]
  end

  def body
    comment_params[:body]
  end

  def make_child_comment
    return if comment_id.blank?

    parent_comment = Comment.find comment_id
    @comment.move_to_child_of(parent_comment)
  end
end
