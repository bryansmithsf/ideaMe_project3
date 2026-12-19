# acts_as_votable keeps these counter columns up to date automatically when
# they exist, so pages can show vote counts without a query per idea.
class AddCachedVotesToIdeas < ActiveRecord::Migration[8.1]
  def up
    change_table :ideas, bulk: true do |t|
      t.integer :cached_votes_total, default: 0, null: false
      t.integer :cached_votes_score, default: 0, null: false
      t.integer :cached_votes_up, default: 0, null: false
      t.integer :cached_votes_down, default: 0, null: false
      t.integer :cached_weighted_score, default: 0, null: false
      t.integer :cached_weighted_total, default: 0, null: false
      t.float :cached_weighted_average, default: 0.0, null: false
    end

    # Backfill the counts for existing ideas from the votes table.
    execute <<~SQL
      UPDATE ideas SET
        cached_votes_up   = counts.up,
        cached_votes_down = counts.down,
        cached_votes_total = counts.up + counts.down,
        cached_votes_score = counts.up - counts.down,
        cached_weighted_score = counts.weighted_up - counts.weighted_down,
        cached_weighted_total = counts.weighted_up + counts.weighted_down,
        cached_weighted_average = CASE WHEN counts.up + counts.down = 0 THEN 0
          ELSE (counts.weighted_up - counts.weighted_down)::float / (counts.up + counts.down) END
      FROM (
        SELECT votable_id,
               COUNT(*) FILTER (WHERE vote_flag) AS up,
               COUNT(*) FILTER (WHERE NOT vote_flag) AS down,
               COALESCE(SUM(vote_weight) FILTER (WHERE vote_flag), 0) AS weighted_up,
               COALESCE(SUM(vote_weight) FILTER (WHERE NOT vote_flag), 0) AS weighted_down
        FROM votes
        WHERE votable_type = 'Idea' AND vote_scope IS NULL
        GROUP BY votable_id
      ) AS counts
      WHERE ideas.id = counts.votable_id
    SQL
  end

  def down
    change_table :ideas, bulk: true do |t|
      t.remove :cached_votes_total, :cached_votes_score, :cached_votes_up, :cached_votes_down,
               :cached_weighted_score, :cached_weighted_total, :cached_weighted_average
    end
  end
end
