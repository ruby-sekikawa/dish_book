module CookingRecordsHelper
  # 種別フィルタのタブを1つ描画する。「すべて」タブの場合は `key` が nil。
  def filter_tab(label, key, active_key)
    active = key.to_s == active_key.to_s

    link_to label,
            cooking_records_path(recipe_type: key.presence),
            class: class_names("filter-tab", "filter-tab--active" => active),
            aria: { current: active ? "page" : nil }
  end

  # 種別ごとにバッジ/カードを色分けするためのCSS修飾クラスを返す。
  def recipe_type_modifier(recipe_type)
    RecipeType.valid?(recipe_type) ? "is-#{recipe_type}" : "is-unknown"
  end
end
