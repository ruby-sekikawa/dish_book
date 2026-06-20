class CookingRecordsController < ApplicationController
  # アルバム画面。通常のアクセスではページ全体を描画し、「もっと見る」
  # （data-turbo-stream リンク）がクリックされた際は Turbo Stream で次ページを追記する。
  def index
    @recipe_type = params[:recipe_type]
    @page = album.page(recipe_type: @recipe_type, offset: params[:offset])

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  rescue CookingRecordsClient::Error => e
    Rails.logger.error("[CookingRecords] #{e.class}: #{e.message}")
    @error = "料理記録の取得に失敗しました。時間をおいて再度お試しください。"

    respond_to do |format|
      format.html { render :index }
      format.turbo_stream { render :error, status: :service_unavailable }
    end
  end

  private

  def album
    @album ||= CookingRecordAlbum.new
  end
end
