class ReleaseNoteExamplesController < ApplicationController
  before_action :set_example, only: [:edit, :update, :destroy]

  def index
    @examples = ReleaseNoteExample.order(created_at: :desc)
  end

  def new
    @example = ReleaseNoteExample.new
  end

  def create
    @example = ReleaseNoteExample.new(example_params)
    if @example.save
      redirect_to release_note_examples_path, notice: "Example created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @example.update(example_params)
      redirect_to release_note_examples_path, notice: "Example updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @example.destroy
    redirect_to release_note_examples_path, notice: "Example deleted successfully.", status: :see_other
  end

  private

  def set_example
    @example = ReleaseNoteExample.find(params[:id])
  end

  def example_params
    params.require(:release_note_example).permit(:title, :content, :kind)
  end
end
