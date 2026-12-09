# Logan and Jun's Grocery: COSC 304 Lab 10

COSC 304 Lab 10, Development stream. An online grocery store built with Java/JSP on Tomcat and Microsoft SQL Server.

**Team:** Junho and Logan

**Email:** kimjunho203@gmail.com, logan.s.clancy@gmail.com

**Feature checklist:** [feature-checklist.pdf](feature-checklist.pdf) (the completed checklist with the points we are claiming)

## Live website

http://13.185.11.37/shop/

## Login credentials

Administrator pages (Administrator Report, Product Management, Warehouse Inventory, Sales Charts) need an administrator account. Customer pages work with any customer account.

| Role | User id | Password |
|---|---|---|
| Administrator (and customer) | `arnold` | `304Arnold!` |
| Customer | `bobby` | `304Bobby!` |

You can also create a new account on the **Create an Account** page (`register.jsp`).

## Running the project locally

You need Docker Desktop.

1. Unzip the project and open a terminal in the project folder (the one that contains `docker-compose.yml`).
2. Create the `.env` file that holds the database password, from the included template:
   ```
   cp .env.example .env
   ```
   (On Windows Command Prompt: `copy .env.example .env`.)
3. Start the database and web server:
   ```
   docker compose up -d --build
   ```
   The first start takes a few minutes while SQL Server starts and the database is created.
4. Open http://localhost/shop/ in a browser.

### Database setup and sample data

The database is created automatically on the first start: Docker runs the scripts in `ddl/` (`ddl/SQLServer_orderdb.ddl` creates the tables, including the `review` table, and loads the products, customers and sample orders).

To reset the database back to the sample data at any time, open http://localhost/shop/loaddata.jsp.

No code changes are needed to run the project.

## Features

The completed feature checklist, with the points we are claiming and the files for each feature, is [feature-checklist.pdf](feature-checklist.pdf).

| Feature | Where to find it |
|---|---|
| Product listing, search, filter by category and price, sorting | Main page → **Begin Shopping** (`listprod.jsp`) |
| Product details, images and reviews | Click a product name (`product.jsp`) |
| Shopping cart with quantity updates and removing items | **View Cart** (`showcart.jsp`) |
| Checkout and ordering | Cart → **Check Out** (`checkout.jsp`) |
| Login, logout and order history | **Log In**, **List All Orders** |
| Registration and account editing | **Create an Account** (`register.jsp`), **My Account** (`account.jsp`) |
| Administrator sales report | **Administrator Report** (`admin.jsp`) |
| Sales charts | **Sales Charts** (`salescharts.jsp`) |
| Warehouse inventory | **Warehouse Inventory** (`inventory.jsp`) |
| Shipping with inventory updates | **Shipment Tests** on the main page (`ship.jsp`) |
| Administrator product management (add/edit/delete) | **Product Management** (`productmanagement.jsp`) |

## Feature walkthrough

A walkthrough of every feature, with screenshots, is in [Walkthrough.pdf](Walkthrough.pdf).

## Sources and AI use

The AI tools and outside sources we used are listed in [PROVENANCE.md](PROVENANCE.md).
