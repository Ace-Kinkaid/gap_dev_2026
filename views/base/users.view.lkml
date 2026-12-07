view: users {
  sql_table_name: `bigquery-public-data.thelook_ecommerce.users` ;;

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}.id ;;
    description: "Unique surrogate integer identifying the registered customer account."
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}.first_name ;;
    description: "Customer given name."
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}.last_name ;;
    description: "Customer family name."
  }

  dimension: full_name {
    type: string
    sql: CONCAT(${first_name}, ' ', ${last_name}) ;;
    description: "Customer full name."
  }

  dimension: email {
    type: string
    sql: ${TABLE}.email ;;
    description: "Customer primary email address."
  }

  dimension: age {
    type: number
    sql: ${TABLE}.age ;;
    value_format_name: decimal_0
    description: "Customer demographic age in years (12 to 70)."
  }

  dimension: age_tier {
    type: tier
    tiers: [18, 25, 35, 45, 55, 65]
    style: integer
    sql: ${age} ;;
    description: "Customer age grouped into standard demographic brackets."
  }

  dimension: gender {
    type: string
    sql: ${TABLE}.gender ;;
    description: "Customer demographic gender ('M' or 'F')."
  }

  dimension: street_address {
    type: string
    sql: ${TABLE}.street_address ;;
    description: "Customer residential street address."
  }

  dimension: city {
    type: string
    sql: ${TABLE}.city ;;
    description: "Customer residential city."
  }

  dimension: state {
    type: string
    sql: ${TABLE}.state ;;
    description: "Customer primary residence state or administrative division."
  }

  dimension: postal_code {
    type: zipcode
    sql: ${TABLE}.postal_code ;;
    description: "Customer residential postal/ZIP code."
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}.country ;;
    description: "Customer country of residence (e.g., 'United States', 'China', 'Brasil', 'United Kingdom')."
  }

  dimension: latitude {
    hidden: yes
    type: number
    sql: ${TABLE}.latitude ;;
    description: "Customer address latitude coordinate."
  }

  dimension: longitude {
    hidden: yes
    type: number
    sql: ${TABLE}.longitude ;;
    description: "Customer address longitude coordinate."
  }

  dimension: location {
    type: location
    sql_latitude: ${latitude} ;;
    sql_longitude: ${longitude} ;;
    description: "Customer residential geographic coordinates (latitude, longitude)."
  }

  dimension: traffic_source {
    type: string
    sql: ${TABLE}.traffic_source ;;
    description: "Original customer acquisition channel ('Search', 'Organic', 'Facebook', 'Email', 'Display')."
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year, day_of_week]
    sql: ${TABLE}.created_at ;;
    description: "UTC timestamp when customer registered their profile account (cohort registration date)."
  }

  # Measures
  measure: customer_count {
    type: count_distinct
    sql: ${id} ;;
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Distinct count of registered customer accounts."
  }

  set: detail {
    fields: [
      id,
      full_name,
      gender,
      age_tier,
      city,
      state,
      country,
      traffic_source,
      created_date
    ]
  }
}
