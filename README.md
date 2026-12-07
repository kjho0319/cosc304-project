# Logan and Jun's Grocery: COSC 304 Lab 10

COSC 304 Lab 10, Development stream. An online grocery store built with Java/JSP on Tomcat and Microsoft SQL Server.

**Team:** Junho Kim and Logan

## Live website

http://13.185.11.37/shop/

## Login credentials

Any customer account can open every page, including the administrator pages (sales report, sales charts, warehouse inventory).

| Role | User id | Password |
|---|---|---|
| Customer / administrator | `arnold` | `304Arnold!` |
| Customer | `bobby` | `304Bobby!` |

You can also create a new account on the **Create an Account** page (`register.jsp`).

<!-- TODO: confirm these accounts work on the cloud server, and update this table if Logan's admin product management uses a separate admin account. -->

## Running the project locally

You need Docker Desktop.

1. Unzip the project and open a terminal in the project folder (the one that contains `docker-compose.yml`).
2. Start the database and web server:
   ```
   docker compose up -d --build
   ```
   The first start takes a few minutes while SQL Server starts and the database is created.
3. Open http://localhost/shop/ in a browser.

### Database setup and sample data

The database is created automatically on the first start: Docker runs the scripts in `ddl/` (`ddl/SQLServer_orderdb.ddl` creates the tables, including the `review` table, and loads the products, customers and sample orders).

To reset the database back to the sample data at any time, open http://localhost/shop/loaddata.jsp.

No code changes are needed to run the project.

## Features

The full list of completed features, the points we are claiming, and the files for each one are in [CHECKLIST.md](CHECKLIST.md).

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
| Administrator product management | <!-- TODO: Logan --> |

## Feature walkthrough

<!-- TODO: Logan's walkthrough with screenshots. Link the PDF here, e.g. [Walkthrough](docs/walkthrough.pdf). -->

## Sources and AI use

The AI tools and outside sources we used are listed in [PROVENANCE.md](PROVENANCE.md).
