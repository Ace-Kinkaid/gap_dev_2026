view: products {
  sql_table_name: `bigquery-public-data.thelook_ecommerce.products` ;;

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}.id ;;
    description: "Unique surrogate integer identifying the catalog product SKU."
  }

  dimension: distribution_center_id {
    hidden: yes
    type: number
    sql: ${TABLE}.distribution_center_id ;;
    description: "Foreign key referencing distribution_centers.id. Primary distribution center fulfilling this product."
  }

  dimension: category {
    type: string
    sql: ${TABLE}.category ;;
    description: "Merchandising category classification (e.g., 'Jeans', 'Tops & Tees', 'Swim', 'Outerwear')."
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "Consumer-facing commercial product title."
  }

  dimension: brand {
    type: string
    sql: ${TABLE}.brand ;;
    description: "Brand or apparel label manufacturer."
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "Department division ('Men' or 'Women')."
  }

  dimension: sku {
    type: string
    sql: ${TABLE}.sku ;;
    description: "Alphanumeric stock keeping unit (SKU) code."
  }

  dimension: retail_price {
    type: number
    sql: ${TABLE}.retail_price ;;
    value_format_name: usd
    description: "Manufacturer Suggested Retail Price (MSRP) / list price in USD."
  }

  dimension: cost {
    type: number
    sql: ${TABLE}.cost ;;
    value_format_name: usd
    description: "Wholesale cost or manufacturing unit cost in USD paid to the supplier."
  }

  # Measures
  measure: product_count {
    type: count
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Count of distinct catalog product SKUs."
  }

  measure: total_retail_price {
    type: sum
    sql: ${retail_price} ;;
    value_format_name: usd
    drill_fields: [detail*]
    description: "Sum of Manufacturer Suggested Retail Price (MSRP) across queried items."
  }

  measure: avg_retail_price {
    type: average
    sql: ${retail_price} ;;
    value_format_name: usd
    drill_fields: [detail*]
    description: "Average catalog MSRP retail price."
  }

  set: detail {
    fields: [
      id,
      sku,
      brand,
      category,
      name,
      department,
      retail_price
    ]
  }
}
