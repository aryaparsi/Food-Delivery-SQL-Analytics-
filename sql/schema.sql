CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    reg_date DATE NOT NULL
);

CREATE TABLE restaurants (
    restaurant_id INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    opening_hours VARCHAR(50) NOT NULL
);

CREATE TABLE riders (
    rider_id INT AUTO_INCREMENT PRIMARY KEY,
    rider_name VARCHAR(100),
    sign_up_date DATE
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    restaurant_id INT NOT NULL,
    order_item VARCHAR(255),
    order_date DATE,
    order_time TIME,
    order_status VARCHAR(20),
    total_amount DECIMAL(10,2),

	CONSTRAINT fk_customers FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),
	
    CONSTRAINT fk_restaurant FOREIGN KEY (restaurant_id)
        REFERENCES restaurants(restaurant_id)
);

CREATE TABLE deliveries (
    delivery_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    delivery_status VARCHAR(35),
    delivery_time TIME,
    rider_id INT NOT NULL,

    CONSTRAINT fk_order FOREIGN KEY (order_id)
        REFERENCES orders(order_id),

    CONSTRAINT fk_rider FOREIGN KEY (rider_id)
        REFERENCES riders(rider_id)
);