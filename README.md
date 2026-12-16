[README.md](https://github.com/user-attachments/files/36457026/README.md)
# Payments wallet: a LookML semantic layer

[![LookML checks](../../actions/workflows/lookml-checks.yml/badge.svg)](../../actions/workflows/lookml-checks.yml)

A personal learning project: a [Looker](https://cloud.google.com/looker) semantic
model, written in LookML, for a card-payments wallet app. Customers link debit
and credit cards to a wallet and pay merchants. The model lets business users
answer questions about spend, approval rates and customer value without writing
SQL, and makes sure every number is calculated the same way.

> **Status:** the LookML is parsed and checked automatically on every push (see
> [How it is checked](#how-it-is-checked)). It has **not** been run against a
> live Looker instance, so the generated SQL is untested. Table and connection
> names are placeholders, written for BigQuery.

## Questions the model answers

| Question | Explore | Fields |
|---|---|---|
| How much did customers spend last month, by merchant category? | Card Transactions | `created_month`, `merchants.category`, `total_spend_gbp` |
| What share of payments are approved, by card network? | Card Transactions | `cards.card_network`, `approval_rate` |
| How many customers were active each week? | Card Transactions | `created_week`, `active_customers` |
| How many customers signed up per month, and how many cards do they link? | Customers | `users.signed_up_month`, `users.count`, `cards.count` |
| Do Premium customers have higher lifetime spend? | Customers | `users.plan`, `user_facts.average_lifetime_spend_gbp` |

## Data model

```mermaid
erDiagram
    USERS ||--o{ CARDS : links
    CARDS ||--o{ TRANSACTIONS : "pays with"
    MERCHANTS ||--o{ TRANSACTIONS : receives
    USERS ||--|| USER_FACTS : "rolled up into"
```

| View | Grain (one row per) | Source |
|---|---|---|
| `users` | customer | `analytics.users` |
| `cards` | card linked to a wallet | `analytics.cards` |
| `merchants` | merchant | `analytics.merchants` |
| `transactions` | card payment (the fact table) | `analytics.transactions` |
| `user_facts` | customer, with lifetime totals | derived table built from `transactions` |

## Repository layout

```
models/payments.model.lkml       connection, caching, the two explores
views/*.view.lkml                one file per view
scripts/check_lookml.py          checks that run without Looker
.github/workflows/               runs the checks on every push
```

## Design choices

**Two explores, on purpose.**

- **Card Transactions** (`transactions`) starts from the fact table and joins
  *out* to users, cards and merchants. Every join is `many_to_one`, so rows are
  never duplicated and every measure is safe.
- **Customers** (`users`) starts from customers and joins *in* to cards and
  transactions. Those joins are `one_to_many`, which **fans out** the customer
  rows: a customer with 20 payments appears 20 times. Because each view has a
  `primary_key` and each join declares its `relationship`, Looker uses
  *symmetric aggregates*, so "Number of Customers" still counts each customer
  once. Without primary keys that count would be silently inflated.

**Measures count approved payments only.** Total spend, average transaction
and active customers ignore declined attempts, so spend isn't inflated.
Approval rate is approved payments divided by all payments.

**A derived table for customer-level questions.** `user_facts` pre-aggregates
first transaction date, lifetime transactions and lifetime spend per customer.
It is persisted and rebuilt once a day via the `daily_refresh` datagroup.

**Guardrails for business users.** Test accounts are filtered out in both
explores with `sql_always_where`, raw join keys are `hidden`, and measures have
labels, descriptions and GBP formatting.

## How it is checked

Looker's own validator needs a Looker instance, so this repo uses the
open-source [`lkml`](https://github.com/joshtemple/lkml) parser plus a small
script. It checks that:

1. every `.lkml` file parses,
2. every view has exactly one primary key,
3. every join declares a `relationship`,
4. every `${view.field}` reference points at a field that exists.

Run it locally:

```bash
pip install -r requirements.txt
python scripts/check_lookml.py
```

GitHub Actions runs the same checks on every push and pull request.

## Using it in Looker

1. Create the tables (or point `sql_table_name` at your own) in a warehouse
   Looker can reach, e.g. BigQuery.
2. In Looker, create a database connection named `payments_warehouse`.
3. Create a LookML project from this Git repository and run **Validate LookML**.

## Next steps

- Load sample data into a free BigQuery sandbox and run the model on a Looker trial.
- Add a `refunds` view and handle the refund-to-transaction fan-out.
- Add LookML data tests and a dashboard.

## License

[MIT](LICENSE)
