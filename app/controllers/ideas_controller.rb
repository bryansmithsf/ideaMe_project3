class IdeasController < ApplicationController
  IDEAS_PER_PAGE = 10

  before_action :require_login_to_view, only: :show
  before_action :require_login_to_post, only: [ :new, :create ]
  before_action :require_login, only: [ :edit, :update, :destroy, :upvote, :downvote ]
  before_action :set_idea, only: [ :show, :edit, :update, :destroy, :upvote, :downvote ]
  before_action :require_owner, only: [ :edit, :update, :destroy ]

  def index
    @page = [ params[:page].to_i, 1 ].max
    ideas = Idea.newest_first.includes(:user)
    @ideas = ideas.offset((@page - 1) * IDEAS_PER_PAGE).limit(IDEAS_PER_PAGE + 1).to_a
    @next_page = @ideas.size > IDEAS_PER_PAGE ? @page + 1 : nil
    @ideas = @ideas.first(IDEAS_PER_PAGE)
    @previous_page = @page > 1 ? @page - 1 : nil
  end

  def show
    @new_comment = Comment.build_from(@idea, current_user.id, "")
  end

  def new
    @idea = Idea.new
  end

  def create
    @idea = current_user.ideas.build(idea_params)
    if @idea.save
      flash[:notice] = "Your idea has been successfully created!"
      redirect_to idea_path(@idea)
    else
      flash[:error] = @idea.errors.full_messages.join(", ")
      redirect_to new_idea_path
    end
  end

  def edit
  end

  def update
    if @idea.update(idea_params)
      redirect_to idea_path(@idea)
    else
      flash[:error] = @idea.errors.full_messages.join(", ")
      redirect_to idea_path(@idea), status: :see_other
    end
  end

  def destroy
    @idea.destroy
    redirect_to ideas_path, status: :see_other
  end

  def upvote
    @idea.upvote_by current_user
    redirect_back fallback_location: idea_path(@idea), status: :see_other
  end

  def downvote
    @idea.downvote_by current_user
    redirect_back fallback_location: idea_path(@idea), status: :see_other
  end

  private

  def set_idea
    @idea = Idea.find(params[:id])
  end

  def require_owner
    return if @idea.user == current_user

    flash[:error] = "You are not authorized to change this idea."
    redirect_to idea_path(@idea), status: :see_other
  end

  def require_login_to_view
    return if logged_in?

    flash[:error] = "Please login to view more about this idea."
    redirect_to ideas_path
  end

  def require_login_to_post
    require_login("Please login to post a new idea.")
  end

  def idea_params
    params.require(:idea).permit(:idea)
  end
end
