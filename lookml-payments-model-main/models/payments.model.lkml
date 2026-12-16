# Model file: says which database connection to use, which view files
# to load, and which "explores" (starting points for analysis) exist.

connection: "payments_warehouse"   # placeholder name, set up in the Looker admin panel

include: "/views/*.view.lkml"

# How long query results are cached before Looker re-runs SQL.
datagroup: daily_refresh {
  sql_trigger: SELECT CURRENT_DATE() ;;
  max_cache_age: "24 hours"
}
persist_with: daily_refresh


# ---------------------------------------------------------------
# Explore 1: transactions
# Base view = transactions (one row per card payment).
# Every join goes from MANY transactions to ONE user / card / merchant,
# so joining them can never duplicate transaction rows (no fan-out).
# ---------------------------------------------------------------
explore: transactions {
  label: "Card Transactions"
  description: "One row per card payment. Start here for spend, volume and merchant analysis."

  # Hide test accounts by default. Users can't remove this filter.
  sql_always_where: ${users.is_test_account} = FALSE ;;

  join: users {
    type: left_outer
    sql_on: ${transactions.user_id} = ${users.user_id} ;;
    relationship: many_to_one
  }

  join: cards {
    type: left_outer
    sql_on: ${transactions.card_id} = ${cards.card_id} ;;
    relationship: many_to_one
  }

  join: merchants {
    type: left_outer
    sql_on: ${transactions.merchant_id} = ${merchants.merchant_id} ;;
    relationship: many_to_one
  }

  join: user_facts {
    type: left_outer
    sql_on: ${transactions.user_id} = ${user_facts.user_id} ;;
    relationship: many_to_one
  }
}


# ---------------------------------------------------------------
# Explore 2: users
# Base view = users (one row per customer).
# Joining transactions here is ONE user to MANY transactions, so each
# user row is repeated once per transaction: this is a fan-out.
# Because every view declares a primary_key and the join says
# one_to_many, Looker uses "symmetric aggregates": users.count still
# counts each user once, even though the rows were duplicated.
# ---------------------------------------------------------------
explore: users {
  label: "Customers"
  description: "One row per customer. Use for sign-ups, activation and customer-level spend."

  sql_always_where: ${users.is_test_account} = FALSE ;;

  join: cards {
    type: left_outer
    sql_on: ${users.user_id} = ${cards.user_id} ;;
    relationship: one_to_many
  }

  join: transactions {
    type: left_outer
    sql_on: ${cards.card_id} = ${transactions.card_id} ;;
    relationship: one_to_many
  }

  join: user_facts {
    type: left_outer
    sql_on: ${users.user_id} = ${user_facts.user_id} ;;
    relationship: one_to_one
  }
}
