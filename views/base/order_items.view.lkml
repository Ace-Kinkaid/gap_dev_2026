view: order_items {
  sql_table_name: `bigquery-public-data.thelook_ecommerce.order_items` ;;

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}.id ;;
    description: "Unique surrogate integer identifying the individual order line item."
  }

  dimension: order_id {
    hidden: yes
    type: number
    sql: ${TABLE}.order_id ;;
    description: "Foreign key referencing orders.order_id. Parent order transaction."
  }

  dimension: user_id {
    hidden: yes
    type: number
    sql: ${TABLE}.user_id ;;
    description: "Foreign key referencing users.id. Customer who bought the item."
  }

  dimension: product_id {
    hidden: yes
    type: number
    sql: ${TABLE}.product_id ;;
    description: "Foreign key referencing products.id. Catalog SKU product definition."
  }

  dimension: inventory_item_id {
    hidden: yes
    type: number
    sql: ${TABLE}.inventory_item_id ;;
    description: "Foreign key referencing inventory_items.id. Specific physical unit picked from inventory."
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Line-item lifecycle state ('Complete', 'Processing', 'Shipped', 'Cancelled', 'Returned')."
  }

  dimension: sale_price {
    type: number
    sql: ${TABLE}.sale_price ;;
    value_format_name: usd
    description: "Transacted retail selling price in USD charged to the customer for this item."
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year, day_of_week]
    sql: ${TABLE}.created_at ;;
    description: "UTC timestamp when line item was ordered."
  }

  dimension_group: shipped {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year, day_of_week]
    sql: ${TABLE}.shipped_at ;;
    description: "UTC timestamp when line item was packed and shipped."
  }

  dimension_group: delivered {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year, day_of_week]
    sql: ${TABLE}.delivered_at ;;
    description: "UTC timestamp when line item was confirmed delivered to customer."
  }

  dimension_group: returned {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year, day_of_week]
    sql: ${TABLE}.returned_at ;;
    description: "UTC timestamp when line item return was received and inspected."
  }

  # Period-over-Period Helper Dimensions
  dimension: is_this_year {
    hidden: yes
    type: yesno
    sql: EXTRACT(YEAR FROM ${created_raw}) = EXTRACT(YEAR FROM CURRENT_TIMESTAMP()) ;;
    description: "Flag indicating whether the line item was created in the current calendar year."
  }

  dimension: is_last_year {
    hidden: yes
    type: yesno
    sql: EXTRACT(YEAR FROM ${created_raw}) = EXTRACT(YEAR FROM CURRENT_TIMESTAMP()) - 1 ;;
    description: "Flag indicating whether the line item was created in the prior calendar year."
  }

  dimension: is_this_month {
    hidden: yes
    type: yesno
    sql: DATE_TRUNC(DATE(${created_raw}), MONTH) = DATE_TRUNC(CURRENT_DATE(), MONTH) ;;
    description: "Flag indicating whether the line item was created in the current calendar month."
  }

  dimension: is_last_month {
    hidden: yes
    type: yesno
    sql: DATE_TRUNC(DATE(${created_raw}), MONTH) = DATE_SUB(DATE_TRUNC(CURRENT_DATE(), MONTH), INTERVAL 1 MONTH) ;;
    description: "Flag indicating whether the line item was created in the prior calendar month."
  }

  # Financial & Volume Measures
  measure: gross_revenue {
    type: sum
    sql: ${sale_price} ;;
    value_format_name: usd
    drill_fields: [detail*]
    description: "Total top-line monetary value of all ordered merchandise before cancellations and returns."
  }

  measure: net_revenue {
    type: sum
    sql: ${sale_price} ;;
    filters: [status: "-Cancelled,-Returned"]
    value_format_name: usd
    drill_fields: [detail*]
    description: "Actual recognized revenue from completed or active merchandise sales, excluding cancelled and returned items."
  }

  measure: total_refund_value {
    type: sum
    sql: ${sale_price} ;;
    filters: [status: "Returned"]
    value_format_name: usd
    drill_fields: [detail*]
    description: "Total monetary value credited back to customers due to product returns."
  }

  measure: item_count {
    type: count
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Total count of ordered line items across all statuses."
  }

  measure: units_sold {
    type: count
    filters: [status: "-Cancelled"]
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Total quantity of physical items purchased in non-cancelled transactions."
  }

  measure: returned_item_count {
    type: count
    filters: [status: "Returned"]
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Count of individual line items returned by customers."
  }

  measure: item_return_rate {
    type: number
    sql: 1.0 * ${returned_item_count} / NULLIF(${item_count}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percentage of ordered items sent back by customers for a refund."
  }

  measure: average_order_value {
    type: number
    sql: 1.0 * ${net_revenue} / NULLIF(${orders.order_count}, 0) ;;
    value_format_name: usd
    drill_fields: [detail*]
    description: "Mean net dollar amount spent per distinct customer order."
  }

  measure: average_basket_size {
    type: number
    sql: 1.0 * ${item_count} / NULLIF(${orders.order_count}, 0) ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
    description: "Mean number of physical items included in each placed customer order."
  }

  # Profitability & Pricing Measures (Cross-View with inventory_items & products)
  measure: cogs {
    type: sum
    sql: ${inventory_items.cost} ;;
    filters: [status: "-Cancelled,-Returned"]
    value_format_name: usd
    drill_fields: [detail*]
    description: "Total supplier procurement/manufacturing cost (COGS) for non-cancelled, non-returned items sold."
  }

  measure: gross_margin {
    type: number
    sql: ${net_revenue} - ${cogs} ;;
    value_format_name: usd
    drill_fields: [detail*]
    description: "Dollar profit retained after deducting Cost of Goods Sold (COGS) from Net Revenue."
  }

  measure: gross_margin_pct {
    type: number
    sql: 1.0 * ${gross_margin} / NULLIF(${net_revenue}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percentage of each net revenue dollar retained as gross profit."
  }

  measure: price_realization_rate {
    type: number
    sql: 1.0 * ${gross_revenue} / NULLIF(${products.total_retail_price}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Ratio of transacted customer selling price relative to catalog MSRP retail price."
  }

  measure: clv_proxy {
    type: number
    sql: 1.0 * ${net_revenue} / NULLIF(${users.customer_count}, 0) ;;
    value_format_name: usd
    drill_fields: [detail*]
    description: "Average cumulative net revenue generated per purchasing customer account."
  }

  # Period-over-Period Measures
  measure: net_revenue_this_year {
    type: sum
    sql: ${sale_price} ;;
    filters: [status: "-Cancelled,-Returned", is_this_year: "Yes"]
    value_format_name: usd
    drill_fields: [detail*]
    description: "Net revenue recognized in the current calendar year."
  }

  measure: net_revenue_last_year {
    type: sum
    sql: ${sale_price} ;;
    filters: [status: "-Cancelled,-Returned", is_last_year: "Yes"]
    value_format_name: usd
    drill_fields: [detail*]
    description: "Net revenue recognized in the prior calendar year."
  }

  measure: net_revenue_yoy_change_pct {
    type: number
    sql: 1.0 * (${net_revenue_this_year} - ${net_revenue_last_year}) / NULLIF(${net_revenue_last_year}, 0) ;;
    value_format_name: percent_1
    description: "Year-over-year percentage change in net revenue (this year vs. last year)."
  }

  measure: net_revenue_this_month {
    type: sum
    sql: ${sale_price} ;;
    filters: [status: "-Cancelled,-Returned", is_this_month: "Yes"]
    value_format_name: usd
    drill_fields: [detail*]
    description: "Net revenue recognized in the current calendar month."
  }

  measure: net_revenue_last_month {
    type: sum
    sql: ${sale_price} ;;
    filters: [status: "-Cancelled,-Returned", is_last_month: "Yes"]
    value_format_name: usd
    drill_fields: [detail*]
    description: "Net revenue recognized in the prior calendar month."
  }

  measure: net_revenue_mom_change_pct {
    type: number
    sql: 1.0 * (${net_revenue_this_month} - ${net_revenue_last_month}) / NULLIF(${net_revenue_last_month}, 0) ;;
    value_format_name: percent_1
    description: "Month-over-month percentage change in net revenue (this month vs. last month)."
  }

  set: detail {
    fields: [
      id,
      order_id,
      created_date,
      status,
      sale_price,
      products.brand,
      products.category
    ]
  }
}
