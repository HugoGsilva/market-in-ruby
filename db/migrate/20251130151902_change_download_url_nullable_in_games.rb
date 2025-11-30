class ChangeDownloadUrlNullableInGames < ActiveRecord::Migration[8.0]
  def change
    change_column_null :games, :download_url, true
  end
end
