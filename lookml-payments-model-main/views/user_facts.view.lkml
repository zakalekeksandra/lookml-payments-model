# A derived table: a small SQL query that Looker runs and treats like a
# table. It rolls transactions up to one row per customer, so customer-level
# questions ("how much has each customer spent in total?") are easy.
view: user_facts {
  derived_table: {
    sql:
      SELECT
        user_id,
        MIN(created_at)  AS first_transaction_at,
        COUNT(*)         AS lifetime_transactions,
        SUM(amount_gbp)  AS lifetime_spend_gbp
      FROM `analytics.transactions`
      WHERE status = 'approved'
      GROUP BY user_id ;;
    datagroup_trigger: daily_refresh   # rebuild once a day (a persistent derived table)
  }

  dimension: user_id {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.user_id ;;
  }

  dimension_group: first_transaction {
    type: time
    timeframes: [date, month]
    sql: ${TABLE}.first_transaction_at ;;
  }

  dimension: lifetime_transactions {
    type: number
    sql: ${TABLE}.lifetime_transactions ;;
  }

  dimension: lifetime_spend_gbp {
    type: number
    value_format_name: gbp
    sql: ${TABLE}.lifetime_spend_gbp ;;
  }

  dimension: lifetime_spend_band {
    type: tier
    tiers: [0, 100, 500, 1000]
    style: integer
    sql: ${lifetime_spend_gbp} ;;
  }

  measure: average_lifetime_spend_gbp {
    type: average
    value_format_name: gbp
    sql: ${lifetime_spend_gbp} ;;
  }
}
