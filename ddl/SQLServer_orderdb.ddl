IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'orders')
BEGIN
  CREATE DATABASE orders;
END;
go

USE orders;
go

DROP TABLE IF EXISTS review;
DROP TABLE IF EXISTS shipment;
DROP TABLE IF EXISTS productinventory;
DROP TABLE IF EXISTS warehouse;
DROP TABLE IF EXISTS orderproduct;
DROP TABLE IF EXISTS incart;
DROP TABLE IF EXISTS product;
DROP TABLE IF EXISTS category;
DROP TABLE IF EXISTS ordersummary;
DROP TABLE IF EXISTS paymentmethod;
DROP TABLE IF EXISTS customer;
DROP TABLE IF EXISTS storeadmin;
go

CREATE TABLE customer (
    customerId          INT IDENTITY,
    firstName           VARCHAR(40),
    lastName            VARCHAR(40),
    email               VARCHAR(50),
    phonenum            VARCHAR(20),
    address             VARCHAR(50),
    city                VARCHAR(40),
    state               VARCHAR(20),
    postalCode          VARCHAR(20),
    country             VARCHAR(40),
    userid              VARCHAR(20),
    password            VARCHAR(30),
    PRIMARY KEY (customerId)
);

CREATE TABLE paymentmethod (
    paymentMethodId     INT IDENTITY,
    paymentType         VARCHAR(20),
    paymentNumber       VARCHAR(30),
    paymentExpiryDate   DATE,
    customerId          INT,
    PRIMARY KEY (paymentMethodId),
    FOREIGN KEY (customerId) REFERENCES customer(customerid)
        ON UPDATE CASCADE ON DELETE CASCADE 
);

CREATE TABLE ordersummary (
    orderId             INT IDENTITY,
    orderDate           DATETIME,
    totalAmount         DECIMAL(10,2),
    shiptoAddress       VARCHAR(50),
    shiptoCity          VARCHAR(40),
    shiptoState         VARCHAR(20),
    shiptoPostalCode    VARCHAR(20),
    shiptoCountry       VARCHAR(40),
    customerId          INT,
    PRIMARY KEY (orderId),
    FOREIGN KEY (customerId) REFERENCES customer(customerid)
        ON UPDATE CASCADE ON DELETE CASCADE 
);

CREATE TABLE category (
    categoryId          INT IDENTITY,
    categoryName        VARCHAR(50),    
    PRIMARY KEY (categoryId)
);

CREATE TABLE product (
    productId           INT IDENTITY,
    productName         VARCHAR(40),
    productPrice        DECIMAL(10,2),
    productImageURL     VARCHAR(100),
    productImage        VARBINARY(MAX),
    productDesc         VARCHAR(1000),
    categoryId          INT,
    PRIMARY KEY (productId),
    FOREIGN KEY (categoryId) REFERENCES category(categoryId)
);

CREATE TABLE orderproduct (
    orderId             INT,
    productId           INT,
    quantity            INT,
    price               DECIMAL(10,2),  
    PRIMARY KEY (orderId, productId),
    FOREIGN KEY (orderId) REFERENCES ordersummary(orderId)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    FOREIGN KEY (productId) REFERENCES product(productId)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE incart (
    orderId             INT,
    productId           INT,
    quantity            INT,
    price               DECIMAL(10,2),  
    PRIMARY KEY (orderId, productId),
    FOREIGN KEY (orderId) REFERENCES ordersummary(orderId)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    FOREIGN KEY (productId) REFERENCES product(productId)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE warehouse (
    warehouseId         INT IDENTITY,
    warehouseName       VARCHAR(30),    
    PRIMARY KEY (warehouseId)
);

CREATE TABLE shipment (
    shipmentId          INT IDENTITY,
    shipmentDate        DATETIME,   
    shipmentDesc        VARCHAR(100),   
    warehouseId         INT, 
    PRIMARY KEY (shipmentId),
    FOREIGN KEY (warehouseId) REFERENCES warehouse(warehouseId)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE productinventory ( 
    productId           INT,
    warehouseId         INT,
    quantity            INT,
    price               DECIMAL(10,2),  
    PRIMARY KEY (productId, warehouseId),   
    FOREIGN KEY (productId) REFERENCES product(productId)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    FOREIGN KEY (warehouseId) REFERENCES warehouse(warehouseId)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE review (
    reviewId            INT IDENTITY,
    reviewRating        INT,
    reviewDate          DATETIME,   
    customerId          INT,
    productId           INT,
    reviewComment       VARCHAR(1000),          
    PRIMARY KEY (reviewId),
    FOREIGN KEY (customerId) REFERENCES customer(customerId)
        ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (productId) REFERENCES product(productId)
        ON UPDATE CASCADE ON DELETE CASCADE
);

INSERT INTO category(categoryName) VALUES ('Climbing Shoes');
INSERT INTO category(categoryName) VALUES ('Harnesses');
INSERT INTO category(categoryName) VALUES ('Ropes & Slings');
INSERT INTO category(categoryName) VALUES ('Carabiners & Quickdraws');
INSERT INTO category(categoryName) VALUES ('Belay Devices');
INSERT INTO category(categoryName) VALUES ('Trad Protection');
INSERT INTO category(categoryName) VALUES ('Helmets');
INSERT INTO category(categoryName) VALUES ('Chalk & Training');

INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('La Sportiva Tarantulace', 1, 'Comfortable, flat-lasted beginner shoe with a Velcro-free lace-up fit. A great first pair for gym sessions and easy outdoor routes.', 119.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Scarpa Origin', 1, 'Soft, forgiving all-rounder that stays comfortable through a long day at the crag. Good for gyms, slabs and moderate sport climbing.', 114.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Evolv Defy', 1, 'Entry-level Velcro shoe with a roomy toe box. Easy on and off, ideal for learning footwork.', 99.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('La Sportiva Solution', 1, 'High-performance downturned shoe built for steep, technical sport climbing and bouldering. Sticky rubber and a precise heel.', 209.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Black Diamond Momentum Harness', 2, 'Comfortable, easy-adjust gym and sport harness with four gear loops. A popular first harness.', 79.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Petzl Corax', 2, 'Fully adjustable all-round harness with adjustable leg loops, suited to sport, trad and indoor climbing.', 89.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Black Diamond Solution Harness', 2, 'Lightweight sport harness with a low-bulk waistbelt and a rear haul loop. Great for long days.', 119.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Petzl Sitta', 2, 'Ultra-light, supportive harness designed for hard sport climbing and projecting.', 189.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Mammut Crag Classic 9.8mm 60m', 3, 'Dependable 9.8 mm single dynamic rope with a dry treatment. A solid all-purpose rope for sport and top-rope.', 199.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Sterling Evolution Velocity 9.8mm 60m', 3, 'Smooth-handling 9.8 mm single rope that suits sport climbing and general crag use.', 229.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Beal Joker 9.1mm 60m', 3, 'Slim 9.1 mm triple-rated rope (single, half and twin) for longer routes and alpine-style days.', 289.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Dyneema Sling 60cm', 3, 'Lightweight sewn runner for extending protection or building anchors. Sold individually.', 12.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Black Diamond Positron Quickdraw', 4, 'Easy-clipping straight-gate and bent-gate pair on a dogbone sling. Core quickdraw for sport routes.', 24.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Petzl Spirit Express Quickdraw', 4, 'Lightweight quickdraw with a wide sling that is easy to grab mid-route.', 29.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Black Diamond HotForge Screwgate', 4, 'Strong, light screwgate locking carabiner for belaying, anchors and rappels.', 17.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Petzl Attache Locking Carabiner', 4, 'Smooth, snag-free locking carabiner with a keylock nose. Good for belay setups.', 14.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Petzl Grigri', 5, 'Assisted-braking belay device that helps catch falls and makes lowering and projecting easier.', 139.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Black Diamond ATC-Guide', 5, 'Versatile tube-style belay device with a guide mode. Handles single and double ropes.', 34.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Mammut Smart 2.0', 5, 'Lightweight assisted-braking style belay device for single ropes. A budget-friendly option.', 39.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Black Diamond Camalot C4 #0.5', 6, 'Industry-standard cam with a wide range. Small size for thin cracks and finger-to-hand placements.', 89.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Black Diamond Camalot C4 #2', 6, 'Mid-sized cam, a rack staple for hand-width cracks. Colour-coded for fast selection.', 99.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Black Diamond Stopper Nut Set', 6, 'Classic passive protection for tapered cracks. Light, simple and reliable.', 79.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Metolius Ultralight Master Cam Set', 6, 'Compact, lightweight cams for small cracks and tight placements.', 159.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Black Diamond Half Dome', 7, 'Durable foam-and-shell helmet at a friendly price. Comfortable fit for multi-pitch and sport.', 74.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Petzl Meteor', 7, 'Very light, well-ventilated helmet. Great for long approaches and all-day climbs.', 119.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Petzl Boreo', 7, 'Robust, easy-to-adjust helmet that offers good coverage and comfort.', 94.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Black Diamond White Gold Chalk 200g', 8, 'Loose chalk for dry hands. Pure and easy to apply, suited to indoor and outdoor use.', 14.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Black Diamond Mondo Chalk Bag', 8, 'Large-mouthed chalk bag with a brush holder and drawcord closure.', 29.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Metolius Competition Chalk Bag', 8, 'Wide-opening chalk bag that makes re-chalking fast between moves.', 24.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Training Hangboard (Wood)', 8, 'Wood fingerboard with varied edges and pockets for finger-strength training. Mounting hardware not included.', 79.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Climbing Tape Roll', 8, 'Rigid athletic tape for protecting skin and supporting fingers on long sessions.', 9.95);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Boar''s Hair Chalk Brush', 8, 'Soft-bristle brush for cleaning holds. Useful for indoor and outdoor climbing.', 8.95);

INSERT INTO warehouse(warehouseName) VALUES ('Main warehouse');
INSERT INTO warehouse(warehouseName) VALUES ('Okanagan gear room');
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (1, 1, 12, 119.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (2, 1, 10, 114.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (3, 1, 14, 99.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (4, 1, 6, 209.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (5, 1, 15, 79.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (6, 1, 11, 89.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (7, 1, 8, 119.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (8, 1, 4, 189.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (9, 1, 9, 199.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (10, 1, 6, 229.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (11, 1, 3, 289.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (12, 1, 40, 12.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (13, 1, 30, 24.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (14, 1, 22, 29.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (15, 1, 35, 17.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (16, 1, 28, 14.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (17, 1, 10, 139.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (18, 1, 18, 34.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (19, 1, 14, 39.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (20, 1, 5, 89.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (21, 1, 1, 99.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (22, 1, 9, 79.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (23, 1, 3, 159.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (24, 1, 16, 74.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (25, 1, 7, 119.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (26, 1, 10, 94.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (27, 1, 45, 14.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (28, 1, 20, 29.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (29, 1, 18, 24.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (30, 1, 6, 79.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (31, 1, 50, 9.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (32, 1, 40, 8.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (1, 2, 5, 119.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (5, 2, 5, 79.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (13, 2, 5, 24.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (17, 2, 5, 139.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (24, 2, 5, 74.95);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (27, 2, 5, 14.95);

INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password) VALUES ('Arnold', 'Anderson', 'a.anderson@gmail.com', '204-111-2222', '103 AnyWhere Street', 'Winnipeg', 'MB', 'R3X 45T', 'Canada', 'arnold' , '304Arnold!');
INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password) VALUES ('Bobby', 'Brown', 'bobby.brown@hotmail.ca', '572-342-8911', '222 Bush Avenue', 'Boston', 'MA', '22222', 'United States', 'bobby' , '304Bobby!');
INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password) VALUES ('Candace', 'Cole', 'cole@charity.org', '333-444-5555', '333 Central Crescent', 'Chicago', 'IL', '33333', 'United States', 'candace' , '304Candace!');
INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password) VALUES ('Darren', 'Doe', 'oe@doe.com', '250-807-2222', '444 Dover Lane', 'Kelowna', 'BC', 'V1V 2X9', 'Canada', 'darren' , '304Darren!');
INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password) VALUES ('Elizabeth', 'Elliott', 'engel@uiowa.edu', '555-666-7777', '555 Everwood Street', 'Iowa City', 'IA', '52241', 'United States', 'beth' , '304Beth!');

-- Administrator accounts
CREATE TABLE storeadmin (
    userid VARCHAR(20) NOT NULL PRIMARY KEY
);

INSERT INTO storeadmin (userid)
VALUES ('arnold');



DECLARE @orderId int
-- Order 1 can be shipped as there is enough inventory
INSERT INTO ordersummary (customerId, orderDate, totalAmount) VALUES (1, '2026-10-15 10:25:55', 419.80)
SELECT @orderId = @@IDENTITY
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 1, 1, 119.95)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 5, 2, 79.95)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 17, 1, 139.95);

INSERT INTO ordersummary (customerId, orderDate, totalAmount) VALUES (2, '2026-10-16 18:00:00', 124.75)
SELECT @orderId = @@IDENTITY
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 13, 5, 24.95);

-- Order 3 cannot be shipped: only 1 of product 21 (Camalot #2) in stock
INSERT INTO ordersummary (customerId, orderDate, totalAmount) VALUES (3, '2026-10-15 03:30:22', 279.85)
SELECT @orderId = @@IDENTITY
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 21, 2, 99.95)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 22, 1, 79.95);

INSERT INTO ordersummary (customerId, orderDate, totalAmount) VALUES (2, '2026-10-17 05:45:11', 336.50)
SELECT @orderId = @@IDENTITY
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 9, 1, 199.95)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 15, 4, 17.95)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 27, 3, 14.95)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 31, 2, 9.95);

INSERT INTO ordersummary (customerId, orderDate, totalAmount) VALUES (5, '2026-10-15 10:25:55', 374.70)
SELECT @orderId = @@IDENTITY
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 24, 1, 74.95)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 28, 2, 29.95)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 30, 3, 79.95);

-- Product images (placeholder SVGs; replace with real photos in shop/img/climbing/)
UPDATE product SET productImageURL = 'img/climbing/1.svg' WHERE productId = 1;
UPDATE product SET productImageURL = 'img/climbing/2.svg' WHERE productId = 2;
UPDATE product SET productImageURL = 'img/climbing/3.svg' WHERE productId = 3;
UPDATE product SET productImageURL = 'img/climbing/4.svg' WHERE productId = 4;
UPDATE product SET productImageURL = 'img/climbing/5.svg' WHERE productId = 5;
UPDATE product SET productImageURL = 'img/climbing/6.svg' WHERE productId = 6;
UPDATE product SET productImageURL = 'img/climbing/7.svg' WHERE productId = 7;
UPDATE product SET productImageURL = 'img/climbing/8.svg' WHERE productId = 8;
UPDATE product SET productImageURL = 'img/climbing/9.svg' WHERE productId = 9;
UPDATE product SET productImageURL = 'img/climbing/10.svg' WHERE productId = 10;
UPDATE product SET productImageURL = 'img/climbing/11.svg' WHERE productId = 11;
UPDATE product SET productImageURL = 'img/climbing/12.svg' WHERE productId = 12;
UPDATE product SET productImageURL = 'img/climbing/13.svg' WHERE productId = 13;
UPDATE product SET productImageURL = 'img/climbing/14.svg' WHERE productId = 14;
UPDATE product SET productImageURL = 'img/climbing/15.svg' WHERE productId = 15;
UPDATE product SET productImageURL = 'img/climbing/16.svg' WHERE productId = 16;
UPDATE product SET productImageURL = 'img/climbing/17.svg' WHERE productId = 17;
UPDATE product SET productImageURL = 'img/climbing/18.svg' WHERE productId = 18;
UPDATE product SET productImageURL = 'img/climbing/19.svg' WHERE productId = 19;
UPDATE product SET productImageURL = 'img/climbing/20.svg' WHERE productId = 20;
UPDATE product SET productImageURL = 'img/climbing/21.svg' WHERE productId = 21;
UPDATE product SET productImageURL = 'img/climbing/22.svg' WHERE productId = 22;
UPDATE product SET productImageURL = 'img/climbing/23.svg' WHERE productId = 23;
UPDATE product SET productImageURL = 'img/climbing/24.svg' WHERE productId = 24;
UPDATE product SET productImageURL = 'img/climbing/25.svg' WHERE productId = 25;
UPDATE product SET productImageURL = 'img/climbing/26.svg' WHERE productId = 26;
UPDATE product SET productImageURL = 'img/climbing/27.svg' WHERE productId = 27;
UPDATE product SET productImageURL = 'img/climbing/28.svg' WHERE productId = 28;
UPDATE product SET productImageURL = 'img/climbing/29.svg' WHERE productId = 29;
UPDATE product SET productImageURL = 'img/climbing/30.svg' WHERE productId = 30;
UPDATE product SET productImageURL = 'img/climbing/31.svg' WHERE productId = 31;
UPDATE product SET productImageURL = 'img/climbing/32.svg' WHERE productId = 32;

INSERT INTO review (reviewRating, reviewDate, customerId, productId, reviewComment) VALUES (5, '2026-10-20 09:00:00', 1, 1, 'Super comfortable for my first season in the gym.');
INSERT INTO review (reviewRating, reviewDate, customerId, productId, reviewComment) VALUES (4, '2026-10-21 14:30:00', 2, 1, 'Good value. Toe box is roomy, so size down if you want a tighter fit.');
INSERT INTO review (reviewRating, reviewDate, customerId, productId, reviewComment) VALUES (5, '2026-10-22 11:10:00', 4, 4, 'Sticky rubber and great on steep terrain. Worth the price.');
INSERT INTO review (reviewRating, reviewDate, customerId, productId, reviewComment) VALUES (5, '2026-10-22 19:45:00', 1, 17, 'Makes belaying on projects so much less stressful.');
INSERT INTO review (reviewRating, reviewDate, customerId, productId, reviewComment) VALUES (4, '2026-10-23 08:20:00', 3, 17, 'Love it, but it takes practice to lower smoothly.');
INSERT INTO review (reviewRating, reviewDate, customerId, productId, reviewComment) VALUES (5, '2026-10-24 16:05:00', 2, 5, 'Comfortable even when hanging for a while.');
INSERT INTO review (reviewRating, reviewDate, customerId, productId, reviewComment) VALUES (4, '2026-10-25 12:00:00', 5, 6, 'Adjustable leg loops fit well over winter layers.');
INSERT INTO review (reviewRating, reviewDate, customerId, productId, reviewComment) VALUES (5, '2026-10-26 10:40:00', 3, 13, 'Clips smoothly and holds up well. Bought a full set.');
INSERT INTO review (reviewRating, reviewDate, customerId, productId, reviewComment) VALUES (4, '2026-10-27 17:15:00', 4, 9, 'Handles nicely and feels durable after many falls.');
INSERT INTO review (reviewRating, reviewDate, customerId, productId, reviewComment) VALUES (5, '2026-10-28 13:30:00', 5, 21, 'A rack staple. Wish it were in stock more often.');
INSERT INTO review (reviewRating, reviewDate, customerId, productId, reviewComment) VALUES (3, '2026-10-29 09:50:00', 1, 24, 'Does the job, but a little heavy for long approaches.');
INSERT INTO review (reviewRating, reviewDate, customerId, productId, reviewComment) VALUES (5, '2026-10-30 15:25:00', 2, 25, 'Light enough that I forget I''m wearing it.');
