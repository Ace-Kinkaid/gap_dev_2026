include: "/views/base/events.view.lkml"
include: "/views/base/users.view.lkml"

explore: events {
  label: "Web Events & E-Commerce Funnel"
  description: "Digital web analytics and conversion funnel model tracking browsing sessions, product views, cart additions, checkout purchases, and traffic source attribution."
  view_name: events

  join: users {
    type: left_outer
    relationship: many_to_one
    sql_on: ${events.user_id} = ${users.id} ;;
  }
}
