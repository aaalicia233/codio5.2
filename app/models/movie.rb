class Movie < ApplicationRecord


  def self.all_ratings
    
    ['G', 'PG', 'PG-13', 'R', 'NC-17']
  end

  def self.with_ratings(ratings_list)
    if ratings_list.nil? || ratings_list.empty?
      return Movie.all
    else
      return Movie.where(rating: ratings_list)
    end
  end

end