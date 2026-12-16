# One row per merchant.
view: merchants {
  sql_table_name: `analytics.merchants` ;;

  dimension: merchant_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.merchant_id ;;
  }

  dimension: merchant_name {
    type: string
    sql: ${TABLE}.merchant_name ;;
  }

  dimension: category {
    description: "Merchant category, e.g. Groceries, Travel, Restaurants"
    type: string
    sql: ${TABLE}.category ;;
  }

  measure: count {
    label: "Number of Merchants"
    type: count
  }
}
