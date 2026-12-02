# Project-on-Organization-called-Target-s
Project on Organization called Target's

Case Study: Analyzing Target's Operations in Brazil (2016-2018)
Introduction
Target is a globally renowned brand and a prominent retailer in the United States. Known for its outstanding value, innovation, and exceptional guest experience, Target aims to be a preferred shopping destination. This case study focuses on Target's operations in Brazil, analyzing a dataset of 100,000 orders placed between 2016 and 2018. The dataset includes various dimensions such as order status, pricing, payment and freight performance, customer location, product attributes, and customer reviews. By exploring this data, we can gain valuable insights into Target's Brazilian operations and provide actionable recommendations for improvement.

The dataset is available in 8 CSV files:
customers.csv: Information about the customers.
sellers.csv: Information about the sellers.
order_items.csv: Details of the order items.
geolocation.csv: Geographical information.
payments.csv: Payment details.
reviews.csv: Customer reviews.
orders.csv: Order details.
products.csv: Product details.


Column Descriptions
customers.csv:
customer_id: ID of the consumer who made the purchase.
customer_unique_id: Unique ID of the consumer.
customer_zip_code_prefix: Zip Code of the consumer’s location.
customer_city: Name of the city from where the order was made.
customer_state: State code from where the order was made.


sellers.csv:
seller_id: Unique ID of the seller.
seller_zip_code_prefix: Zip Code of the seller’s location.
seller_city: Name of the city of the seller.
seller_state: State code.


order_items.csv:
order_id: Unique ID of the order.
order_item_id: Unique ID of each item ordered.
product_id: Unique ID of each product.
seller_id: Unique ID of the seller.
shipping_limit_date: Date before which the product must be shipped.
price: Price of the products ordered.
freight_value: Freight cost for delivery.


geolocations.csv:
geolocation_zip_code_prefix: First 5 digits of Zip Code.
geolocation_lat: Latitude.
geolocation_lng: Longitude.
geolocation_city: City.
geolocation_state: State.


payments.csv:
order_id: Unique ID of the order.
payment_sequential: Sequences of payments in case of EMI.
payment_type: Mode of payment used.
payment_installments: Number of installments for EMI purchase.
payment_value: Total amount paid for the purchase order.


orders.csv:
order_id: Unique ID of the order.
customer_id: ID of the consumer who made the purchase.
order_status: Status of the order.
order_purchase_timestamp: Timestamp of the purchase.
order_delivered_carrier_date: Delivery date at which carrier made the delivery.
order_delivered_customer_date: Date at which customer received the product.
order_estimated_delivery_date: Estimated delivery date.


reviews.csv:
review_id: ID of the review.
order_id: Unique ID of the order.
review_score: Review score given by the customer.
review_comment_title: Title of the review.
review_comment_message: Review comments.
review_creation_date: Timestamp of the review creation.
review_answer_timestamp: Timestamp of the review answered.


products.csv:
product_id: Unique identifier for the product.
product_category_name: Name of the product category.
product_name_length: Length of the product name.
product_description_length: Length of the product description.
product_photos_qty: Number of photos of each product.
product_weight_g: Weight of the product in grams.
product_length_cm: Length of the product in centimeters.
product_height_cm: Height of the product in centimeters.
product_width_cm: Width of the product in centimeters


Provide insights and recommendations based on the analysis:
•	Customers & Repeat Orders: There are 99,441 total orders across 96,096 unique customers (out of 99,441 customer rows), with 1,12,650 total items ordered and an average review rating of 4.11. Each order gets its own customer ID, while a single unique customer ID can place repeat orders over time.

•	Strong Growth Over Time: Orders jumped from 329 in 2016 (0.33% share) to 45,101 in 2017 (45.35% share), and reached 54,011 in 2018 (54.31% share)—a 19.76% year-over-year increase from 2017 to 2018 on a much larger base. Between January and August, total order cost rose from 3,610,270.15 in 2017 to 8,643,531.14 in 2018 (139.42% growth).

•	Order Pace & Time of Day: On average, a new order arrives every 671.50 seconds (11.19 minutes), with a maximum gap of 5,410,280 seconds. Most orders happen in the Afternoon (44,130), followed by Night (28,331), while Morning (22,240) is roughly half of the afternoon volume and Dawn is the quietest (4,740).
•	Regional Concentration & Seller Gap: Customers order from 27 states and 4,119 cities, but sellers operate in 23 states (3,095 sellers).  (SP) leads by a wide margin with 40,302 unique customers (41.92% share), whereas states like RR, AP, and AC have very low order counts.

•	Delivery Speed & Shipping Costs: Across 98,666 orders with items, total item value is 13,591,643.70 (avg 120.65) and total freight is 2,251,909.54 (avg 19.99, or 16.57% of item price). Deliveries are fastest in states like SP (8.70 days average) and slowest in remote states like RR (29.34 days average), where average shipping fees are also highest (42.98 in RR vs. 15.15 in SP).

•	Payments & Installments: Credit card brings in the highest total payment value each year (reaching 6,856,147.77 in 2018), while debit card (and not_defined in 2018) sits at the lowest total. Most orders use single or low installments (such as 1 and 2 installments), though multi-month installments up to 10 and beyond are also used.


Simple Recommendations You Can Include:
•	Expand Seller Coverage: Onboard sellers in states where customers are ordering (27 states) but seller presence is missing (23 seller states) to reduce shipping times and freight costs in distant regions.

•	Boost Morning & Off-Peak Orders: Offer morning promotions, bundle deals, or payment incentives to lift morning order volume closer to afternoon levels.

•	Improve Delivery & Expectations in Slow States: Work with logistics partners in high-delay, high-freight states (RR, AP, AM, AL, PA) and keep estimated delivery dates realistic so customers aren't caught off guard.

•	Support Popular Payment & Installment Options: Keep checkout smooth for credit cards and popular installment plans, while cleaning up not_defined payment entries during data prep.

