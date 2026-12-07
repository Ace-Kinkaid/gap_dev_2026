view: orders {
  sql_table_name: `bigquery-public-data.thelook_ecommerce.orders` ;;

  dimension: order_id {
    primary_key: yes
    hidden: yes
    type: number
    sql: ${TABLE}.order_id ;;
    description: "Unique surrogate integer identifying the order transaction header."
  }

  dimension: user_id {
    hidden: yes
    type: number
    sql: ${TABLE}.user_id ;;
    description: "Foreign key referencing users.id. Customer account placing the order."
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Order lifecycle status. Allowed values: 'Complete', 'Processing', 'Shipped', 'Cancelled', 'Returned'."
  }

  dimension: gender {
    type: string
    sql: ${TABLE}.gender ;;
    description: "Customer gender classification associated with the order ('M' or 'F')."
  }

  dimension: num_of_item {
    type: number
    sql: ${TABLE}.num_of_item ;;
    value_format_name: decimal_0
    description: "Denormalized count of items contained in this order basket."
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year, day_of_week]
    sql: ${TABLE}.created_at ;;
    description: "UTC timestamp when customer submitted the checkout order."
  }

  dimension_group: shipped {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year, day_of_week]
    sql: ${TABLE}.shipped_at ;;
    description: "UTC timestamp when order left the distribution center. NULL if cancelled or still processing."
  }

  dimension_group: delivered {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year, day_of_week]
    sql: ${TABLE}.delivered_at ;;
    description: "UTC timestamp when carrier delivered parcel to customer."
  }

  dimension_group: returned {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year, day_of_week]
    sql: ${TABLE}.returned_at ;;
    description: "UTC timestamp when order return was processed by warehouse."
  }

  # Fulfillment & SLA Dimensions
  dimension: hours_to_ship {
    type: number
    sql: TIMESTAMP_DIFF(${shipped_raw}, ${created_raw}, HOUR) ;;
    value_format_name: decimal_1
    description: "Hours elapsed between customer checkout order placement and physical warehouse dispatch."
  }

  dimension: shipping_sla_breached {
    type: yesno
    sql: ${hours_to_ship} > 48 ;;
    description: "Indicates whether warehouse dispatch exceeded the 48-hour fulfillment SLA benchmark."
  }

  dimension: shipping_sla_tier {
    type: tier
    tiers: [24, 48, 72]
    style: integer
    sql: ${hours_to_ship} ;;
    description: "Fulfillment lead time bucketed into SLA tiers (hours to ship)."
  }

  dimension: hours_in_transit {
    type: number
    sql: TIMESTAMP_DIFF(${delivered_raw}, ${shipped_raw}, HOUR) ;;
    value_format_name: decimal_1
    description: "Hours elapsed between warehouse dispatch and carrier delivery to customer doorstep."
  }

  dimension: days_to_deliver {
    type: number
    sql: TIMESTAMP_DIFF(${delivered_raw}, ${shipped_raw}, DAY) ;;
    value_format_name: decimal_1
    description: "Calendar days elapsed between warehouse dispatch and carrier delivery."
  }

  dimension: order_to_delivery_days {
    type: number
    sql: TIMESTAMP_DIFF(${delivered_raw}, ${created_raw}, DAY) ;;
    value_format_name: decimal_1
    description: "Total customer wait time in days from order creation to doorstep delivery."
  }

  # Period-over-Period Helper Dimensions
  dimension: is_this_year {
    hidden: yes
    type: yesno
    sql: EXTRACT(YEAR FROM ${created_raw}) = EXTRACT(YEAR FROM CURRENT_TIMESTAMP()) ;;
    description: "Flag indicating whether the order was created in the current calendar year."
  }

  dimension: is_last_year {
    hidden: yes
    type: yesno
    sql: EXTRACT(YEAR FROM ${created_raw}) = EXTRACT(YEAR FROM CURRENT_TIMESTAMP()) - 1 ;;
    description: "Flag indicating whether the order was created in the prior calendar year."
  }

  dimension: is_this_month {
    hidden: yes
    type: yesno
    sql: DATE_TRUNC(DATE(${created_raw}), MONTH) = DATE_TRUNC(CURRENT_DATE(), MONTH) ;;
    description: "Flag indicating whether the order was created in the current calendar month."
  }

  dimension: is_last_month {
    hidden: yes
    type: yesno
    sql: DATE_TRUNC(DATE(${created_raw}), MONTH) = DATE_SUB(DATE_TRUNC(CURRENT_DATE(), MONTH), INTERVAL 1 MONTH) ;;
    description: "Flag indicating whether the order was created in the prior calendar month."
  }

  # Measures
  measure: order_count {
    type: count_distinct
    sql: ${order_id} ;;
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Total count of distinct customer transaction baskets placed."
  }

  measure: cancelled_order_count {
    type: count_distinct
    sql: ${order_id} ;;
    filters: [status: "Cancelled"]
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Count of distinct orders terminated prior to dispatch (status = 'Cancelled')."
  }

  measure: cancellation_rate {
    type: number
    sql: 1.0 * ${cancelled_order_count} / NULLIF(${order_count}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Proportion of orders terminated prior to dispatch."
  }

  measure: avg_fulfillment_lead_time_hours {
    type: average
    sql: ${hours_to_ship} ;;
    filters: [status: "Shipped,Complete"]
    value_format_name: decimal_1
    drill_fields: [detail*]
    description: "Average hours elapsed between customer checkout order placement and physical warehouse dispatch."
  }

  measure: avg_carrier_transit_hours {
    type: average
    sql: ${hours_in_transit} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
    description: "Average hours elapsed between warehouse dispatch and carrier delivery."
  }

  measure: avg_order_to_delivery_days {
    type: average
    sql: ${order_to_delivery_days} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
    description: "Average total customer wait time in days from click to doorstep delivery."
  }

  measure: shipped_order_count {
    hidden: yes
    type: count_distinct
    sql: ${order_id} ;;
    filters: [shipped_date: "-NULL"]
    description: "Count of distinct orders that have been dispatched from a distribution center."
  }

  measure: on_time_shipped_order_count {
    hidden: yes
    type: count_distinct
    sql: ${order_id} ;;
    filters: [shipped_date: "-NULL", hours_to_ship: "<= 48"]
    description: "Count of distinct shipped orders dispatched within the 48-hour SLA."
  }

  measure: on_time_shipping_rate {
    type: number
    sql: 1.0 * ${on_time_shipped_order_count} / NULLIF(${shipped_order_count}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percentage of shipped orders dispatched from warehouse facilities within the 48-hour SLA benchmark."
  }

  # Period-over-Period Measures
  measure: order_count_this_year {
    type: count_distinct
    sql: ${order_id} ;;
    filters: [is_this_year: "Yes"]
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Distinct order count for the current calendar year."
  }

  measure: order_count_last_year {
    type: count_distinct
    sql: ${order_id} ;;
    filters: [is_last_year: "Yes"]
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Distinct order count for the prior calendar year."
  }

  measure: order_count_yoy_change_pct {
    type: number
    sql: 1.0 * (${order_count_this_year} - ${order_count_last_year}) / NULLIF(${order_count_last_year}, 0) ;;
    value_format_name: percent_1
    description: "Year-over-year percentage change in distinct order count (this year vs. last year)."
  }

  measure: order_count_this_month {
    type: count_distinct
    sql: ${order_id} ;;
    filters: [is_this_month: "Yes"]
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Distinct order count for the current calendar month."
  }

  measure: order_count_last_month {
    type: count_distinct
    sql: ${order_id} ;;
    filters: [is_last_month: "Yes"]
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Distinct order count for the prior calendar month."
  }

  measure: order_count_mom_change_pct {
    type: number
    sql: 1.0 * (${order_count_this_month} - ${order_count_last_month}) / NULLIF(${order_count_last_month}, 0) ;;
    value_format_name: percent_1
    description: "Month-over-month percentage change in distinct order count (this month vs. last month)."
  }

  set: detail {
    fields: [
      order_id,
      created_date,
      status,
      num_of_item,
      hours_to_ship,
      shipping_sla_breached
    ]
  }
}
