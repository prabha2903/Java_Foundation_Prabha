# Day 3 – Agile and Scrum: Foundations and Backlog Workshop
**Set 1 – Online Grocery Delivery Application (FreshCart)**

---

## 1. Product Vision & Scrum Roles

### Product Vision Statement
> "For busy local shoppers who want a convenient way to buy daily essentials without visiting a physical store, **FreshCart** is an online grocery ordering and home-delivery application that provides fast browsing, seamless checkout, and real-time delivery tracking. Unlike generic third-party delivery apps, our product connects directly to our regional supermarket inventory for guaranteed freshness and zero markup prices."

### Scrum Roles & Anti-Patterns

| Scrum Role | Core Responsibility | Common Anti-Pattern |
| :--- | :--- | :--- |
| **Product Owner (PO)** | Maximizes product value and manages/prioritizes the Product Backlog. | **The Absent / Proxy PO:** Being unavailable to clarify requirements during the Sprint or delegating backlog ownership to someone without decision-making authority. |
| **Scrum Master (SM)** | Coaches the team on Scrum practices, facilitates events, and removes impediments. | **The Taskmaster / Project Manager:** Assigning daily tasks to developers and demanding status updates instead of fostering self-management. |
| **Developers** | Cross-functional professionals committed to delivering a usable Increment each Sprint. | **Working in Silos:** Picking only specialized tasks (e.g., frontend vs. backend) and ignoring high-priority backlog items that need team collaboration. |

---

## 2. Epics & User Stories (12 Stories)

### Epic 1: Browse and Search
* **US-01:** As a shopper, I want to search for groceries by item name, so that I can quickly find specific products.
* **US-02:** As a shopper, I want to filter products by category (e.g., Dairy, Produce, Bakery), so that I can browse specific sections easily.
* **US-03:** As a shopper, I want to see real-time stock availability on product cards, so that I don't add out-of-stock items to my cart.
* **US-04 *(Initial Draft)*:** As a shopper, I want the search bar to be fast and suggest items with photos and prices, so that I have a good experience.

### Epic 2: Cart and Checkout
* **US-05:** As a shopper, I want to add items and adjust quantities in my cart, so that I can buy the exact amount I need.
* **US-06:** As a shopper, I want to apply a promo code at checkout, so that I can get discounts on my order.
* **US-07:** As a shopper, I want to select a preferred 2-hour delivery time slot, so that groceries arrive when I am home.
* **US-08:** As a shopper, I want to pay using UPI, Credit/Debit Card, or Cash on Delivery, so that I can choose my preferred payment method.

### Epic 3: Delivery Tracking & Management
* **US-09:** As a shopper, I want to receive an order confirmation notification with an order ID, so that I know my order was placed successfully.
* **US-10:** As a shopper, I want to view the live status of my order (Packed, Out for Delivery, Delivered), so that I know when to expect my groceries.
* **US-11:** As a store picker, I want to view a list of items for an incoming order, so that I can pack them accurately.
* **US-12 *(Initial Draft)*:** As a developer, I want to integrate the Google Maps API database schema, so that tracking works later.

---

## 3. INVEST Checklist & Rewritten Stories

All 12 stories were evaluated against **INVEST** (**I**ndependent, **N**egotiable, **V**aluable, **E**stimable, **S**mall, **T**estable). Stories **US-01 to US-03** and **US-05 to US-11** pass all criteria. Two stories failed and were rewritten:

### Rewrite 1: US-04
* **Why it failed:** Violates **Small** (combines speed, autocomplete, images, and pricing) and **Testable** ("fast" and "good experience" are subjective).
* **Rewritten US-04:** *"As a shopper, I want to see up to 5 auto-suggested product names after typing 3 characters in the search bar, so that I can find items faster."*

### Rewrite 2: US-12
* **Why it failed:** Violates **Valuable** and **Independent** because it is written as a technical database task rather than delivering end-user business value.
* **Rewritten US-12:** *"As a shopper, I want to view my delivery driver's live location on a map once my order is out for delivery, so that I know exactly how far away they are."*

---

## 4. Acceptance Criteria (Given / When / Then)

1. **US-01: Product Search (Positive)**
   * **Given** the shopper is on the home screen,
   * **When** they enter "Organic Milk" into the search bar and tap Search,
   * **Then** a list of matching organic milk products with prices and images is displayed.

2. **US-05: Cart Quantity Update (Positive)**
   * **Given** the shopper has 1 loaf of bread in their cart,
   * **When** they tap the "+" button next to the item,
   * **Then** the item quantity updates to 2 and the cart subtotal increases accordingly.

3. **US-06: Apply Expired Promo Code (Negative Scenario)**
   * **Given** the shopper is on the checkout screen with a cart total of ₹400,
   * **When** they enter an expired promo code "SAVE50" and tap Apply,
   * **Then** the system rejects the code and displays the error message "This promo code has expired."

4. **US-08: Cash on Delivery Payment (Positive)**
   * **Given** the shopper is on the payment screen with a valid delivery address and time slot selected,
   * **When** they select "Cash on Delivery" and tap "Place Order",
   * **Then** the order is confirmed without requiring online payment gateway details.

5. **US-10: Order Status Tracking (Positive)**
   * **Given** a store picker has marked Order #1024 as "Packed" and handed it to a driver,
   * **When** the shopper opens the "My Orders" page,
   * **Then** the order status displays "Out for Delivery."

---

## 5. Prioritised & Estimated Product Backlog

### Reference Story Justification
* **Selected Reference Story:** **US-05 (Add items and adjust cart quantities) = 2 Story Points.**
* **Justification:** It represents standard, well-understood CRUD operations with zero third-party API dependencies and minimal technical risk. The team has high confidence in its complexity, making it an ideal baseline to size smaller (1 pt) and more complex stories (3, 5, 8 pts) via Planning Poker.

### Backlog Table (MoSCoW & Fibonacci Story Points)

| ID | Epic | User Story | MoSCoW Priority | Story Points |
| :--- | :--- | :--- | :--- | :---: |
| **US-01** | Browse & Search | Search groceries by item name | **Must Have** | 3 |
| **US-02** | Browse & Search | Filter products by category | **Must Have** | 2 |
| **US-05** | Cart & Checkout | Add items and adjust cart quantities | **Must Have** | 2 *(Reference)* |
| **US-07** | Cart & Checkout | Select 2-hour delivery time slot | **Must Have** | 3 |
| **US-08** | Cart & Checkout | Pay via UPI, Card, or Cash on Delivery | **Must Have** | 5 |
| **US-09** | Delivery Tracking | Receive order confirmation with Order ID | **Must Have** | 1 |
| **US-11** | Delivery Tracking | Store picker view of items to pack | **Must Have** | 3 |
| **US-03** | Browse & Search | View real-time stock availability | **Should Have** | 5 |
| **US-10** | Delivery Tracking | View live order status milestones | **Should Have** | 3 |
| **US-06** | Cart & Checkout | Apply promo code at checkout | **Could Have** | 3 |
| **US-04** | Browse & Search | Search bar autocomplete suggestions | **Could Have** | 5 |
| **US-12** | Delivery Tracking | Live driver location on a map | **Won't Have (this release)** | 8 |

---

## 6. Governance & JIRA Board
* View our full [Definition of Ready & Definition of Done](./DoR_and_DoD.md).

### JIRA Backlog Screenshot
![FreshCart](FreshCart-1.png)