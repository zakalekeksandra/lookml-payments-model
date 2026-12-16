# One row per card payment.
view: transactions {
  sql_table_name: `analytics.transactions` ;;

  dimension: transaction_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.transaction_id ;;
  }

  # Join keys: hidden so business users don't pick raw IDs by mistake.
  dimension: user_id {
    hidden: yes
    type: string
    sql: ${TABLE}.user_id ;;
  }

  dimension: card_id {
    hidden: yes
    type: string
    sql: ${TABLE}.card_id ;;
  }

  dimension: merchant_id {
    hidden: yes
    type: string
    sql: ${TABLE}.merchant_id ;;
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.created_at ;;
  }

  dimension: status {
    description: "approved, declined or refunded"
    type: string
    sql: ${TABLE}.status ;;
  }

  dimension: is_approved {
    type: yesno
    sql: ${status} = 'approved' ;;
  }

  dimension: amount_gbp {
    description: "Payment amount converted to GBP"
    type: number
    value_format_name: gbp
    sql: ${TABLE}.amount_gbp ;;
  }

  # Groups amounts into bands for histograms, e.g. "10 to 49.99".
  dimension: amount_band {
    type: tier
    tiers: [10, 50, 100, 500]
    style: relational
    sql: ${amount_gbp} ;;
  }

  # ---------- Measures ----------

  measure: count {
    label: "Number of Transactions"
    type: count
    drill_fields: [transaction_id, created_date, merchants.merchant_name, amount_gbp, status]
  }

  measure: approved_count {
    label: "Approved Transactions"
    type: count
    filters: [is_approved: "yes"]
  }

  measure: approval_rate {
    description: "Approved transactions divided by all transactions"
    type: number
    value_format_name: percent_1
    sql: 1.0 * ${approved_count} / NULLIF(${count}, 0) ;;
  }

  measure: total_spend_gbp {
    description: "Sum of approved payment amounts"
    type: sum
    value_format_name: gbp
    sql: ${amount_gbp} ;;
    filters: [is_approved: "yes"]
  }

  measure: average_transaction_gbp {
    type: average
    value_format_name: gbp
    sql: ${amount_gbp} ;;
    filters: [is_approved: "yes"]
  }

  measure: active_customers {
    description: "Customers with at least one approved transaction"
    type: count_distinct
    sql: ${user_id} ;;
    filters: [is_approved: "yes"]
  }
}
