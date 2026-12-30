DROP SCHEMA IF EXISTS ecommerce CASCADE;
CREATE SCHEMA ecommerce;

CREATE TABLE ecommerce.users (
    user_id     INTEGER PRIMARY KEY,
    signup_date DATE NOT NULL,
    device      VARCHAR(10) NOT NULL,
    channel     VARCHAR(20) NOT NULL,
    city        VARCHAR(30) NOT NULL
);
CREATE TABLE ecommerce.products (
    product_id   INTEGER PRIMARY KEY,
    product_name VARCHAR(50) NOT NULL,
    category     VARCHAR(20) NOT NULL,
    price        NUMERIC(12,0) NOT NULL
);
CREATE TABLE ecommerce.orders (
    order_id     INTEGER PRIMARY KEY,
    session_id   INTEGER NOT NULL,
    user_id      INTEGER NOT NULL REFERENCES ecommerce.users,
    order_time   TIMESTAMP NOT NULL,
    total_amount NUMERIC(14,0) NOT NULL
);
CREATE TABLE ecommerce.order_items (
    order_id   INTEGER NOT NULL REFERENCES ecommerce.orders,
    product_id INTEGER NOT NULL REFERENCES ecommerce.products,
    quantity   INTEGER NOT NULL,
    unit_price NUMERIC(12,0) NOT NULL,
    PRIMARY KEY (order_id, product_id)
);

CREATE TABLE ecommerce.events (
    event_id   INTEGER,
    session_id INTEGER,
    user_id    INTEGER,
    product_id INTEGER,
    event_type VARCHAR(20),
    event_time TIMESTAMP,
    device     VARCHAR(10),
    payment_method VARCHAR(20)
);
