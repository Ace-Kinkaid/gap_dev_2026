view: events {
  sql_table_name: `bigquery-public-data.thelook_ecommerce.events` ;;

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}.id ;;
    description: "Unique surrogate integer identifying the web interaction event."
  }

  dimension: user_id {
    hidden: yes
    type: number
    sql: ${TABLE}.user_id ;;
    description: "Foreign key referencing users.id. NULL for unauthenticated/guest visitor sessions."
  }

  dimension: session_id {
    type: string
    sql: ${TABLE}.session_id ;;
    description: "Alphanumeric GUID identifying the browser session."
  }

  dimension: sequence_number {
    type: number
    sql: ${TABLE}.sequence_number ;;
    value_format_name: decimal_0
    description: "1-based ordinal step number within the specific browsing session."
  }

  dimension: event_type {
    type: string
    sql: ${TABLE}.event_type ;;
    description: "Funnel stage event classification: 'home', 'department', 'product', 'cart', 'purchase', 'cancel'."
  }

  dimension: traffic_source {
    type: string
    sql: ${TABLE}.traffic_source ;;
    description: "Acquisition channel attributing the session visit."
  }

  dimension: browser {
    type: string
    sql: ${TABLE}.browser ;;
    description: "Client web browser engine ('Chrome', 'Safari', 'Firefox', 'IE')."
  }

  dimension: uri {
    type: string
    sql: ${TABLE}.uri ;;
    description: "Uniform Resource Identifier endpoint visited (e.g., '/cart', '/department/women/category/jeans')."
  }

  dimension: ip_address {
    type: string
    sql: ${TABLE}.ip_address ;;
    description: "Client IP address string."
  }

  dimension: city {
    type: string
    sql: ${TABLE}.city ;;
    description: "IP-geolocated city."
  }

  dimension: state {
    type: string
    sql: ${TABLE}.state ;;
    description: "IP-geolocated state or administrative province."
  }

  dimension: postal_code {
    type: zipcode
    sql: ${TABLE}.postal_code ;;
    description: "IP-geolocated postal code."
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year, day_of_week]
    sql: ${TABLE}.created_at ;;
    description: "UTC timestamp when the web page interaction occurred."
  }

  # Funnel Measures
  measure: event_count {
    type: count
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Total count of recorded clickstream interaction events."
  }

  measure: unique_sessions {
    type: count_distinct
    sql: ${session_id} ;;
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Count of unique user browsing sessions recorded on digital web storefronts."
  }

  measure: browse_sessions {
    type: count_distinct
    sql: ${session_id} ;;
    filters: [event_type: "home,department"]
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Browsing sessions that visited the home or department landing pages."
  }

  measure: product_view_sessions {
    type: count_distinct
    sql: ${session_id} ;;
    filters: [event_type: "product"]
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Browsing sessions that viewed at least one product catalog detail page."
  }

  measure: cart_sessions {
    type: count_distinct
    sql: ${session_id} ;;
    filters: [event_type: "cart"]
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Browsing sessions that added at least one item into their digital cart."
  }

  measure: purchase_sessions {
    type: count_distinct
    sql: ${session_id} ;;
    filters: [event_type: "purchase"]
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Browsing sessions that completed an online order transaction."
  }

  measure: cart_abandonment_rate {
    type: number
    sql: 1.0 - (1.0 * ${purchase_sessions} / NULLIF(${cart_sessions}, 0)) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percentage of sessions where a shopper added merchandise to a cart but exited before checkout completion."
  }

  measure: funnel_conversion_rate {
    type: number
    sql: 1.0 * ${purchase_sessions} / NULLIF(${unique_sessions}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Overall conversion rate from initial storefront arrival to final purchase transaction."
  }

  set: detail {
    fields: [
      id,
      session_id,
      created_time,
      event_type,
      traffic_source,
      browser,
      uri
    ]
  }
}
