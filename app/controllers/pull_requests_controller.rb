class PullRequestsController < ApplicationController
  before_action :set_release
  before_action :set_pull_request, only: [:edit, :update, :destroy]

  def new
    @pull_request = @release.pull_requests.new
  end

  def create
    @pull_request = @release.pull_requests.new(pull_request_params)
    if @pull_request.save
      redirect_to @release, notice: "Pull Request created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @pull_request.update(pull_request_params)
      redirect_to @release, notice: "Pull Request updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @pull_request.destroy
    redirect_to @release, notice: "Pull Request deleted successfully.", status: :see_other
  end

  private

  def set_release
    @release = Release.find(params[:release_id])
  end

  def set_pull_request
    @pull_request = @release.pull_requests.find(params[:id])
  end

  def pull_request_params
    params.require(:pull_request).permit(:title, :description, :commits)
  end
end
