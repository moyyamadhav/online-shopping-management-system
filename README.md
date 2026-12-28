# Online Shopping Management System (MySQL)

A SQL database project for managing customers, product categories, products, orders, order items and payments. The project also includes business queries for sales and customer analysis.

## Tech used
- MySQL 8.0+
- SQL: joins, aggregate functions, subqueries, CTEs and window functions

## Database tables
| Table | Purpose |
|---|---|
| `customers` | Customer contact and address details |
| `categories` | Product categories |
| `products` | Product price, stock and category |
| `orders` | Customer orders and order status |
| `orderdetails` | Products and quantities in each order |
| `payments` | Payment mode, amount and status |

## Project files
- `schema.sql` – creates the database and tables with keys and constraints.
- `seed_data.sql` – inserts the sample records.
- `analysis_queries.sql` – sales, product, customer, payment and dashboard queries.

## How to run
1. Open MySQL Workbench or another MySQL 8.0+ client.
2. Run `schema.sql`.
3. Run `seed_data.sql`.
4. Run `analysis_queries.sql` to view the reports.

Run the files in the order shown above.

## Analysis included
- Customer order counts and purchase value
- Customer ranking using `RANK()`
- Best-selling products and category-wise sales
- Monthly and daily sales summaries
- Payment and order status reports
- Customers with no orders and products never ordered
- Low-stock products and repeat customers
- Best product in each category using CTEs
- Latest order per customer using `ROW_NUMBER()`
- Monthly running sales total
- Dashboard KPI query

## Notes
- Monetary columns use `DECIMAL` instead of `FLOAT` to avoid floating-point rounding issues.
- Foreign keys connect customers, categories, products, orders, order details and payments.
- Cancelled and returned orders are excluded from the sales-analysis queries where appropriate.
- The sample records are practice data. Replace them with approved sample data before publishing if any contact details belong to real people.
- This is a database/reporting project. It does not include a website, shopping cart UI or live payment integration.

## Possible next improvements
- Add indexes for frequently filtered columns.
- Add a trigger or stored procedure for stock updates when an order is placed.
- Add a view for monthly sales and another for customer purchase summaries.
- Add validation for payment totals against order totals.
