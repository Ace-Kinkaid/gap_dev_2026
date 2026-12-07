include: "/views/base/inventory_items.view.lkml"
include: "/views/base/products.view.lkml"
include: "/views/base/distribution_centers.view.lkml"

explore: inventory_items {
  label: "Inventory & Warehouse Health"
  description: "Supply chain and merchandising model for tracking stocked inventory valuation, in-stock units, and aging stock over 90 days across distribution centers."
  view_name: inventory_items

  join: products {
    type: left_outer
    relationship: many_to_one
    sql_on: ${inventory_items.product_id} = ${products.id} ;;
  }

  join: distribution_centers {
    type: left_outer
    relationship: many_to_one
    sql_on: ${inventory_items.product_distribution_center_id} = ${distribution_centers.id} ;;
  }
}
