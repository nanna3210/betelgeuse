---
notion_page_id: 3f5db6aa-17a8-8119-8995-da89f4a6e406
---

# MySQL Practice Questions for ecommerce_db

Below are 200 MySQL practice questions designed to help you master various MySQL concepts using the ecommerce_db schema. The questions are grouped by topic to cover a wide range of skills, from basic queries to advanced topics like window functions and transactions. Work through them one by one, and feel free to seek clarification if you encounter issues.

## 1. Basic SELECT Queries (20 Questions)
1. Retrieve all columns from the customers table.
2. List the names and emails of all customers.
3. Display all categories available in the categories table.
4. Show the product names and prices from the products table.
5. Find all orders with their order_id and order_date.
6. List all payments with their payment method and amount.
7. Display the names of customers from New York.
8. Show products with a price greater than 50.00.
9. List orders with status 'DELIVERED'.
10. Retrieve all suppliers with their contact email.
11. Show products with stock less than 50.
12. Display all discounts with their discount percentage.
13. List customers whose email ends with '@email.com'.
14. Show orders placed on September 1, 2025.
15. Retrieve all product reviews with a rating of 5.
16. List shipping details where the shipping method is 'EXPRESS'.
17. Show products in the 'Electronics' category.
18. Display all payments made using 'CREDIT_CARD'.
19. List suppliers whose address contains 'New York'.
20. Show discounts with a minimum order amount less than 100.00.

## 2. Sorting and Limiting (10 Questions)
21. List all customers sorted by name in ascending order.
22. Show the 5 most expensive products.
23. Display orders sorted by order_date in descending order.
24. List products sorted by stock in ascending order, limiting to 3 results.
25. Show suppliers sorted by supplier_name in descending order.
26. Retrieve the top 3 highest-rated product reviews.
27. List payments sorted by amount in descending order, limiting to 5.
28. Show discounts sorted by discount_percentage in ascending order.
29. Display customers from Chicago, sorted by created_at in descending order.
30. List products in the 'Books' category, sorted by price in descending order, limiting to 2.

## 3. Aggregate Functions (15 Questions)
31. Count the total number of customers.
32. Calculate the total stock of all products.
33. Find the average price of products in the 'Electronics' category.
34. Show the total amount of all payments.
35. Count the number of orders with status 'PENDING'.
36. Find the maximum price of products.
37. Calculate the minimum discount percentage in the discounts table.
38. Count the number of reviews per product.
39. Find the total shipping cost across all shipping details.
40. Calculate the average rating of products in the 'Books' category.
41. Show the total quantity of items ordered in all orders.
42. Find the sum of supply prices for each supplier.
43. Count the number of orders per customer.
44. Calculate the average shipping cost for 'EXPRESS' shipping method.
45. Find the minimum and maximum order amounts in the payments table.

## 4. Joins (20 Questions)
46. List all products along with their category names.
47. Show orders with customer names and emails.
48. Display order items with product names and prices.
49. Retrieve all payments with corresponding order dates.
50. List products supplied by each supplier.
51. Show reviews with customer names and product names.
52. Display shipping details with order status.
53. List all orders with their shipping addresses.
54. Show products with their supplier names and supply prices.
55. Retrieve customers who have placed orders, including order IDs.
56. List products with no reviews.
57. Show orders with no payments.
58. Display categories with the number of products in each.
59. List suppliers who supply products in the 'Electronics' category.
60. Show orders with their total order item quantities.
61. Retrieve customers who have written reviews.
62. List products with their average review ratings.
63. Show orders with their payment methods and shipping methods.
64. Display suppliers who supply products priced above 500.00.
65. List categories with no products.

## 5. Subqueries (15 Questions)
66. Find customers who have placed orders after September 3, 2025.
67. List products with prices higher than the average product price.
68. Show orders with total payment amounts greater than 1000.00.
69. Retrieve products with stock less than the average stock.
70. Find customers who have not placed any orders.
71. List products with at least one review rated 5.
72. Show orders with shipping costs above the average shipping cost.
73. Retrieve suppliers who supply the most expensive product.
74. Find customers who have made payments using 'PAYPAL'.
75. List products not ordered in any order.
76. Show discounts applicable to orders with amounts over 50.00.
77. Find orders placed by customers from 'Chicago'.
78. List products supplied by suppliers located in 'New York'.
79. Show customers who have reviewed products in the 'Books' category.
80. Retrieve orders with no shipping details.

## 6. String Functions (10 Questions)
81. List customers with their names in uppercase.
82. Show product names with the first letter capitalized.
83. Concatenate customer name and email with a space separator.
84. Find products with 'phone' in their name (case-insensitive).
85. Display suppliers with the first 10 characters of their address.
86. Replace 'St' with 'Street' in shipping addresses.
87. List customers whose email contains 'john'.
88. Show product names with their length (number of characters).
89. Trim whitespace from supplier names (if any).
90. Concatenate product name and price with a '$' symbol.

## 7. Date and Time Functions (10 Questions)
91. List orders placed in September 2025.
92. Show customers who joined after September 2, 2025.
93. Calculate the number of days between order_date and shipped_date.
94. Display payments made on the same day as their order.
95. Show reviews written in the first week of September 2025.
96. List discounts that are active on September 17, 2025.
97. Find orders shipped within 2 days of placement.
98. Show the year and month of each order.
99. List customers with their account age in days (as of September 17, 2025).
100. Display payments made after 12:00 PM on any day.

## 8. Grouping and HAVING (15 Questions)
101. Count the number of orders per status.
102. Show the total payment amount per payment method.
103. List categories with more than 1 product.
104. Find customers with more than 1 order.
105. Show products with an average review rating above 4.
106. List suppliers with total supply prices above 1000.00.
107. Count the number of reviews per rating.
108. Show cities with more than 2 customers.
109. Find products with total ordered quantity greater than 5.
110. List shipping methods with total shipping costs above 20.00.
111. Show categories with average product price above 100.00.
112. Find customers with total payment amounts above 500.00.
113. List products with more than 2 suppliers.
114. Show order dates with more than 1 order placed.
115. Find payment methods used in more than 2 payments.

## 9. Advanced Joins (10 Questions)
116. List all products with their categories, including categories with no products (LEFT JOIN).
117. Show customers and their orders, including customers with no orders (LEFT JOIN).
118. Display products and their reviews, including products with no reviews (LEFT JOIN).
119. List orders and their shipping details, including orders with no shipping (LEFT JOIN).
120. Show suppliers and their products, including suppliers with no products (LEFT JOIN).
121. Display products and their suppliers, including products with no suppliers (LEFT JOIN).
122. List orders with payments, including orders with no payments (LEFT JOIN).
123. Show customers and their reviews, including customers with no reviews (LEFT JOIN).
124. List products in 'Electronics' with their suppliers using a RIGHT JOIN.
125. Display all possible combinations of categories and discounts (CROSS JOIN).

## 10. Window Functions (10 Questions)
126. Rank products by price within each category.
127. Assign a row number to orders based on order_date.
128. Calculate the running total of payment amounts ordered by payment_date.
129. Find the top 3 products by stock in each category.
130. Rank customers by total order amount.
131. Calculate the average rating per product, including a rank based on average rating.
132. Show the difference in price from the average price within each category.
133. List orders with their rank based on total order items quantity.
134. Calculate the cumulative stock per category ordered by product_id.
135. Show products with their rank based on number of reviews.

## 11. Indexes and Performance (10 Questions)
136. Create an index on the email column of the customers table.
137. Create a composite index on order_id and product_id in the order_items table.
138. Show the indexes on the products table.
139. Create an index on the status column of the orders table.
140. Drop the index on the email column of the customers table.
141. Create a unique index on the discount_code column in the discounts table.
142. Show the execution plan for retrieving all orders with status 'DELIVERED'.
143. Create an index on the review_date column of the product_reviews table.
144. Find products with price > 100.00 and explain the query execution.
145. Create an index on the category_name column of the categories table.

## 12. Transactions and Data Modification (15 Questions)
146. Insert a new customer and start a transaction.
147. Update the stock of a product with product_id 1 by subtracting 10, within a transaction.
148. Delete an order with order_id 4 and its order items, within a transaction.
149. Rollback a transaction after inserting a new product.
150. Commit a transaction after updating a customer's city.
151. Insert a new order and its order items in a single transaction.
152. Update the status of all 'PENDING' orders to 'SHIPPED' in a transaction.
153. Delete all reviews with a rating of 1 in a transaction.
154. Insert a new discount and commit the transaction.
155. Update the price of all products in the 'Books' category by increasing it by 10%, in a transaction.
156. Insert a new supplier and a product_supplier entry in a transaction.
157. Delete all discounts that have expired as of September 17, 2025, in a transaction.
158. Update the shipping cost for 'STANDARD' shipping to 6.99 in a transaction.
159. Insert a new review and commit the transaction.
160. Rollback a transaction after deleting a customer.

## 13. Complex Queries (15 Questions)
161. Find the top 5 customers with the highest total order amounts.
162. List products that have never been ordered.
163. Show the average order amount per city.
164. Find products with more reviews than the average number of reviews per product.
165. List customers who have ordered products from multiple categories.
166. Show the top 3 most frequently ordered products.
167. Find orders with total item quantities greater than the average order quantity.
168. List customers who have not written any reviews.
169. Show products supplied by more than one supplier.
170. Find the total revenue per category (price * quantity from order_items).
171. List customers with orders but no payments.
172. Show products with stock below 50 and no orders placed.
173. Find the supplier with the highest total supply price.
174. List orders with shipping costs higher than the average payment amount.
175. Show customers who have placed orders in all available categories.

## 14. Views and Stored Procedures (10 Questions)
176. Create a view showing product names and their category names.
177. Create a view of orders with customer names and total order amounts.
178. Create a stored procedure to insert a new customer.
179. Create a stored procedure to update product stock by product_id.
180. Create a view showing products with their average review ratings.
181. Create a stored procedure to cancel an order by order_id.
182. Create a view of active discounts as of September 17, 2025.
183. Create a stored procedure to retrieve all orders for a given customer_id.
184. Create a view showing suppliers and the number of products they supply.
185. Create a stored procedure to apply a discount to an order.

## 15. Triggers (10 Questions)
186. Create a trigger to update product stock after inserting an order_item.
187. Create a trigger to log deleted orders in a new audit table.
188. Create a trigger to prevent inserting negative stock values in products.
189. Create a trigger to set the shipped_date to NULL when an order is cancelled.
190. Create a trigger to update the payment amount when an order_item is updated.
191. Create a trigger to prevent deleting customers with active orders.
192. Create a trigger to insert a default review rating of 3 if none is provided.
193. Create a trigger to update the order status to 'SHIPPED' when shipped_date is set.
194. Create a trigger to log changes to product prices in a price_history table.
195. Create a trigger to prevent inserting discounts with negative percentages.

## 16. Miscellaneous and Edge Cases (15 Questions)
196. List all tables in the ecommerce_db database.
197. Show the structure of the order_items table.
198. Find duplicate email addresses in the customers table (if any).
199. List all foreign keys in the ecommerce_db database.
200. Export the customers table data to a CSV file (write the query to simulate this).

---

Practice these questions one by one to cover all MySQL topics. They are designed to test your skills progressively, from basic to advanced. If you encounter issues with any question, feel free to ask for clarification or solutions!