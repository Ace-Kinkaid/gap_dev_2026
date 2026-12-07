view: distribution_centers {
  sql_table_name: `bigquery-public-data.thelook_ecommerce.distribution_centers` ;;

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}.id ;;
    description: "Unique surrogate integer identifying the warehouse distribution center."
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "Facility commercial name (e.g., 'Memphis TN', 'Houston TX', 'Philadelphia PA')."
  }

  dimension: latitude {
    hidden: yes
    type: number
    sql: ${TABLE}.latitude ;;
    description: "Latitude geographic coordinate of the distribution center."
  }

  dimension: longitude {
    hidden: yes
    type: number
    sql: ${TABLE}.longitude ;;
    description: "Longitude geographic coordinate of the distribution center."
  }

  dimension: location {
    type: location
    sql_latitude: ${latitude} ;;
    sql_longitude: ${longitude} ;;
    description: "Geographic coordinates (latitude, longitude) of the distribution center."
  }

  measure: distribution_center_count {
    type: count
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Count of physical distribution center facilities."
  }

  set: detail {
    fields: [
      id,
      name,
      location
    ]
  }
}
