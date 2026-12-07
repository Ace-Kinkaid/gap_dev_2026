test: order_items_pk_is_unique {
  explore_source: order_items {
    column: id {}
    column: item_count {}
    filters: {
      field: order_items.created_date
      value: "last 30 days"
    }
  }
  assert: id_is_unique {
    expression: ${order_items.item_count} = 1 ;;
  }
}

test: orders_pk_is_unique {
  explore_source: order_items {
    column: order_id { field: orders.order_id }
    column: order_count { field: orders.order_count }
    filters: {
      field: orders.created_date
      value: "last 30 days"
    }
  }
  assert: order_id_is_unique {
    expression: ${orders.order_count} = 1 ;;
  }
}

test: gross_margin_pct_bounded {
  explore_source: order_items {
    column: gross_margin_pct {}
    filters: {
      field: order_items.created_date
      value: "last 30 days"
    }
  }
  assert: margin_pct_within_bounds {
    expression: ${order_items.gross_margin_pct} >= -1.0 AND ${order_items.gross_margin_pct} <= 1.0 ;;
  }
}
