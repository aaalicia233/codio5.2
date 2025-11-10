class MoviesController < ApplicationController
  before_action :set_movie, only: %i[ show edit update destroy ]

  # GET /movies or /movies.json
# app/controllers/movies_controller.rb

def index
  @all_ratings = Movie.all_ratings

  # Check if new settings were submitted (Refresh button)
  is_new_submission = params[:commit] || params[:ratings] || params[:sort_by]

  if is_new_submission
    # 1. New submission: Use params and update session

    # Handle ratings
    if params[:ratings]
      @ratings_to_show_hash = params[:ratings] # e.g. {"G"=>"1"}
      @ratings_to_show = @ratings_to_show_hash.keys # e.g. ["G"]
    else
      # No boxes checked = show all
      @ratings_to_show_hash = {}
      @ratings_to_show = @all_ratings
    end
    
    # Handle sorting
    @sort_by = params[:sort_by]

    # Store settings in session
    session[:ratings] = @ratings_to_show_hash
    session[:sort_by] = @sort_by

  elsif session[:ratings] || session[:sort_by]
    # 2. Navigating back (e.g. "Back to List")
    #    Params are nil, but session has settings.
    #    Redirect to the "remembered" URL with params.
    
    redirect_to movies_path(ratings: session[:ratings], sort_by: session[:sort_by])
    return # IMPORTANT: Must return after redirect

  else
    # 3. First-time visit (No params, no session)
    #    Use defaults
    @ratings_to_show_hash = {}
    @ratings_to_show = @all_ratings
    @sort_by = nil
  end

  # --- Final Database Query ---
  # @ratings_to_show and @sort_by are now set from one of the 3 branches
  @movies = Movie.with_ratings(@ratings_to_show).order(@sort_by)
end

  # GET /movies/1 or /movies/1.json
  def show
  end

  # GET /movies/new
  def new
    @movie = Movie.new
  end

  # GET /movies/1/edit
  def edit
  end

  # POST /movies or /movies.json
  def create
    @movie = Movie.new(movie_params)

    respond_to do |format|
      if @movie.save
        format.html { redirect_to @movie, notice: "Movie was successfully created." }
        format.json { render :show, status: :created, location: @movie }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @movie.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /movies/1 or /movies/1.json
  def update
    respond_to do |format|
      if @movie.update(movie_params)
        format.html { redirect_to @movie, notice: "Movie was successfully updated." }
        format.json { render :show, status: :ok, location: @movie }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @movie.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /movies/1 or /movies/1.json
  def destroy
    @movie.destroy!

    respond_to do |format|
      format.html { redirect_to movies_path, status: :see_other, notice: "Movie was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_movie
      @movie = Movie.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def movie_params
      params.require(:movie).permit(:title, :rating, :description, :release_date)
    end
end
