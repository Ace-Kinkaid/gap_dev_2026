view: inventory_items {
  sql_table_name: `bigquery-public-data.thelook_ecommerce.inventory_items` ;;

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}.id ;;
    description: "Unique surrogate integer identifying the physical inventory item piece."
  }

  dimension: product_id {
    hidden: yes
    type: number
    sql: ${TABLE}.product_id ;;
    description: "Foreign key referencing products.id. Product catalog specification."
  }

  dimension: product_distribution_center_id {
    hidden: yes
    type: number
    sql: ${TABLE}.product_distribution_center_id ;;
    description: "Foreign key referencing distribution_centers.id. Physical warehouse storing this unit."
  }

  dimension: cost {
    type: number
    sql: ${TABLE}.cost ;;
    value_format_name: usd
    description: "Acquisition cost in USD for this specific inventory piece."
  }

  dimension: product_category {
    type: string
    sql: ${TABLE}.product_category ;;
    description: "Denormalized product category snapshot at stocking time."
  }

  dimension: product_name {
    type: string
    sql: ${TABLE}.product_name ;;
    description: "Denormalized product title snapshot at stocking time."
  }

  dimension: product_brand {
    type: string
    sql: ${TABLE}.product_brand ;;
    description: "Denormalized brand name snapshot at stocking time."
  }

  dimension: product_retail_price {
    type: number
    sql: ${TABLE}.product_retail_price ;;
    value_format_name: usd
    description: "Denormalized catalog list price snapshot at stocking time."
  }

  dimension: product_department {
    type: string
    sql: ${TABLE}.product_department ;;
    description: "Denormalized department snapshot ('Men' or 'Women')."
  }

  dimension: product_sku {
    type: string
    sql: ${TABLE}.product_sku ;;
    description: "Denormalized SKU code snapshot at stocking time."
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year, day_of_week]
    sql: ${TABLE}.created_at ;;
    description: "UTC timestamp when this unit was received and stocked at the warehouse."
  }

  dimension_group: sold {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year, day_of_week]
    sql: ${TABLE}.sold_at ;;
    description: "UTC timestamp when this unit was purchased and allocated. NULL if still in stock."
  }

  dimension: is_sold {
    type: yesno
    sql: ${sold_raw} IS NOT NULL ;;
    description: "Indicates whether the physical inventory unit has been sold and allocated."
  }

  dimension: days_in_inventory {
    type: number
    sql: TIMESTAMP_DIFF(CURRENT_TIMESTAMP(), ${created_raw}, DAY) ;;
    value_format_name: decimal_0
    description: "Number of days elapsed since the inventory unit was received at the warehouse."
  }

  # Measures
  measure: total_cost {
    type: sum
    sql: ${cost} ;;
    value_format_name: usd
    drill_fields: [detail*]
    description: "Total acquisition cost of inventory items (COGS when joined to sold order items)."
  }

  measure: stocked_inventory_value {
    type: sum
    sql: ${cost} ;;
    filters: [is_sold: "No"]
    value_format_name: usd
    drill_fields: [detail*]
    description: "Total wholesale cost value of all unsold inventory pieces physically sitting in warehouse facilities."
  }

  measure: in_stock_units {
    type: count
    filters: [is_sold: "No"]
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Total physical units available in warehouses for immediate order allocation."
  }

  measure: aging_stock_over_90_days_units {
    type: count
    filters: [is_sold: "No", days_in_inventory: "> 90"]
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Unsold inventory units residing in warehouses longer than 90 days from initial receipt date."
  }

  measure: total_inventory_units {
    type: count
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Total count of physical inventory units tracked across all statuses."
  }

  set: detail {
    fields: [
      id,
      product_brand,
      product_category,
      product_name,
      cost,
      is_sold,
      days_in_inventory
    ]
  }
}
