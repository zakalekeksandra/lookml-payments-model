# One row per card a customer has linked to their wallet.
view: cards {
  sql_table_name: `analytics.cards` ;;

  dimension: card_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.card_id ;;
  }

  dimension: user_id {
    hidden: yes             # join key only, users see it via the users view
    type: string
    sql: ${TABLE}.user_id ;;
  }

  dimension: card_network {
    description: "Visa or Mastercard"
    type: string
    sql: ${TABLE}.card_network ;;
  }

  dimension: card_type {
    description: "Debit or Credit"
    type: string
    sql: ${TABLE}.card_type ;;
  }

  dimension_group: linked {
    type: time
    timeframes: [date, month]
    sql: ${TABLE}.linked_at ;;
  }

  measure: count {
    label: "Number of Cards"
    type: count
  }
}
