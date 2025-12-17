class ReleasesController < ApplicationController
  before_action :set_release, only: [:show, :edit, :update, :destroy, :generate_notes]

  def index
    @releases = Release.order(created_at: :desc)
  end

  def show
    @pull_requests = @release.pull_requests
  end

  def new
    @release = Release.new
  end

  def edit
  end

  def create
    @release = Release.new(release_params)

    if @release.save
      redirect_to @release, notice: "Release created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @release.update(release_params)
      redirect_to @release, notice: "Release updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @release.destroy
    redirect_to releases_url, notice: "Release deleted.", status: :see_other
  end

  def generate_notes
    dev_example = ReleaseNoteExample.where(kind: "dev").order(created_at: :desc).first
    customer_example = ReleaseNoteExample.where(kind: "customer").order(created_at: :desc).first

    begin
      @release.generate_notes_from_ai!(dev_example: dev_example, customer_example: customer_example)
      redirect_to @release, notice: "Notes generated successfully."
    rescue => e
      redirect_to @release, alert: "Error generating notes: #{e.message}"
    end
  end

  private

  def set_release
    @release = Release.find(params[:id])
  end

  def release_params
    params.require(:release).permit(:title, :description)
  end
end
