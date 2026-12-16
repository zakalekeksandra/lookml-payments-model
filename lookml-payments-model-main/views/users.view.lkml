# One row per customer.
view: users {
  sql_table_name: `analytics.users` ;;

  dimension: user_id {
    primary_key: yes        # needed so Looker can de-duplicate after fan-outs
    type: string
    sql: ${TABLE}.user_id ;;
  }

  dimension_group: signed_up {
    type: time
    timeframes: [date, week, month, quarter, year]
    sql: ${TABLE}.signed_up_at ;;
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country_code ;;
  }

  dimension: plan {
    description: "Subscription plan, e.g. Standard, Premium"
    type: string
    sql: ${TABLE}.plan ;;
  }

  dimension: is_test_account {
    hidden: yes
    type: yesno
    sql: ${TABLE}.is_test_account ;;
  }

  measure: count {
    label: "Number of Customers"
    type: count
    drill_fields: [user_id, country, plan, signed_up_date]
  }
}
