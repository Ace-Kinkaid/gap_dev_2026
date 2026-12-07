connection: "sample_retail_data"

label: "Gap Demo 2026 - Retail Analytics"

datagroup: gap_demo_2026_default_datagroup {
  description: "Triggers cache invalidation when new order items are loaded."
  sql_trigger: SELECT MAX(created_at) FROM `bigquery-public-data.thelook_ecommerce.order_items` ;;
  max_cache_age: "24 hours"
}

persist_with: gap_demo_2026_default_datagroup

include: "/views/base/*.view.lkml"
include: "/explores/*.explore.lkml"
include: "/tests/*.lkml"
