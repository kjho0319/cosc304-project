# Provenance: AI and External Sources

COSC 304 Lab 10 (Development stream). Team: Junho Kim and Logan.

This file records the AI tools and outside sources I used in my part of the project, as required by the Lab 10 instructions.

## AI assistance

**Tool:** Claude 
**Used by:** Junho Kim
**Date:** December 7, 2026

**How I used it:** I used Claude to generate the code for the features below, based on the Lab 10 feature checklist and our existing Lab 7 to 9 code. I chose the features, reviewed the code, and am responsible for testing and understanding all of it.

| Checklist feature | Points | Files |
|---|---|---|
| Advanced product search, filtering, sorting | 3 | `shop/listprod.jsp` (modified) |
| Cart quantity updates and removing items | 3 | `shop/showcart.jsp` (modified), `shop/updatecart.jsp` (new) |
| User registration and account editing | 4 | `shop/register.jsp`, `shop/account.jsp`, `shop/accountfields.jspf` (new) |
| Product reviews and validation | 4 | `shop/reviews.jspf`, `shop/addreview.jsp` (new), `shop/product.jsp` (1 include line added) |
| View and update warehouse inventory | 5 | `shop/inventory.jsp` (new) |
| Advanced reporting with charts | 4 | `shop/salescharts.jsp` (new) |

Claude also made small navigation changes: it added links to `shop/index.jsp` and a "Create an account" link to `shop/login.jsp`.

Files not listed above were written by our team without this AI assistance.

## External libraries and sources

| Source | URL | How I used it |
|---|---|---|
| Chart.js 4.4.1 (loaded from jsDelivr CDN) | https://www.chartjs.org | Draws the charts on `salescharts.jsp` |
| COSC 304 course repository (starter code and schema) | https://github.com/rlawrenc/cosc_304 | Lab starter files and the `orders` database schema |

## Verification

- I checked that all new and changed JSP files compile as Java.
- I will test each feature by hand on the running site (Docker on localhost and the cloud server) before submission.



Logan
## AI used

| Source | URL | How I used it |
|---|---|---|
|ChatGPT | [[https://www.chartjs.org](https://asana.com/resources/executive-summary-examples)](https://chatgpt.com/c/6b184523-5098-83e8-891e-0ab37ed346c5) | created an executive summary based off my project with some light modifications |
|ChatGPT | [[[https://www.chartjs.org](https://asana.com/resources/executive-summary-examples)](https://chatgpt.com/c/6b184523-5098-83e8-891e-0ab37ed346c5)](https://chatgpt.com/c/6b184aa4-0a7c-83ea-a63b-c30856af1ad1) | generated all images used for the products |
|ChatGPT | https://chatgpt.com/c/6b12fb2f-f0d8-83ea-ab0e-9634320ddd01 | walked me through setting up AWS and making sure my billing plan was correct |
|ChatGPT | https://chatgpt.com/c/6b18891f-ee04-83e9-afd9-53565ac78138| generated code for Administrator product management (add/edit/delete) feature that i reviewed and edited to confirm corectness|
| ChatGPT | https://chatgpt.com/c/6b18922c-5a68-83e9-961d-96374d64a928 | added css and made the page more appealing overall, added some security features such as making only the admin see admin associated activities |




