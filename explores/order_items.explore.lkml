include: "/views/base/order_items.view.lkml"
include: "/views/base/orders.view.lkml"
include: "/views/base/inventory_items.view.lkml"
include: "/views/base/products.view.lkml"
include: "/views/base/users.view.lkml"
include: "/views/base/distribution_centers.view.lkml"

explore: order_items {
  label: "Order Items & Sales Performance"
  description: "Core transactional model for analyzing gross/net revenue, gross margin, AOV, return rates, fulfillment SLAs, and customer demographics."
  view_name: order_items

  join: orders {
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_items.order_id} = ${orders.order_id} ;;
  }

  join: inventory_items {
    type: left_outer
    relationship: one_to_one
    sql_on: ${order_items.inventory_item_id} = ${inventory_items.id} ;;
  }

  join: products {
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_items.product_id} = ${products.id} ;;
  }

  join: users {
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_items.user_id} = ${users.id} ;;
  }

  join: distribution_centers {
    type: left_outer
    relationship: many_to_one
    sql_on: ${products.distribution_center_id} = ${distribution_centers.id} ;;
  }
}
