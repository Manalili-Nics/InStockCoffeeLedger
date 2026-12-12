# In Stock Coffee Ledger

A Flutter inventory management and stock-control application built for coffee shops, beverage suppliers, and multi-location operations (**Main Store** and **Warehouse**). Designed with an espresso and warm parchment aesthetic, **In Stock Coffee Ledger** tracks product records, stock availability, sales totals, restock alerts, inventory health, and role-based local sessions using `SharedPreferences`.

---

## Visual Identity & Architecture

* **Color Palette:** Deep Espresso (`#3E2723`), Roasted Walnut (`#5D4037` / `#6D4C41`), Warm Parchment (`#FAF6F0`), and Crisp Ledger White
* **Local Persistence:** JSON-serialized `SharedPreferences` storage (`InventoryStorage`) managing `Product` records, local user accounts, and active `SessionUser` roles (`Owner`, `Manager`, `Staff`, or `Guest`)
* **Project Structure:**
  * `lib/models/product_model.dart` — Core `Product` data model and computed inventory metrics (`availableQty`, `totalValue`, `totalSalesIncome`, `stockStatus`, estimated supply days)
  * `lib/services/inventory_storage.dart` — Local persistence, session management, and `SessionUser` handling
  * `lib/screens/` — All application screens and workflows

---

## Application Screens & Features

| Screen | File | Key Capabilities |
| :--- | :--- | :--- |
| **Splash / Welcome** | `splash_screen.dart` | Branded coffee ledger entry screen with auto-transition and **Enter Workspace** action |
| **Dashboard / Home** | `home_screen.dart` | Active user role badge, **Monthly Income**, **Stock Valuation**, 2×2 KPI grid (`Total Products`, `Product Categories`, `Total Sold`, `Low / Out`), `On-Hand` / `Reserved` / `Available` summary, quick actions, and **Restock Alerts** |
| **Inventory Management** | `inventory_list_screen.dart` | Live search (name, SKU, barcode, supplier), category filter chips, stock status badges (`In Stock`, `Low Stock`, `Out of Stock`), and confirmation-guarded `+` / `-` stock adjustments |
| **Add Product** | `add_product_screen.dart` | Form validation and creation of new product records with SKU, barcode, category, location, quantities, pricing, supplier, and storage notes |
| **Edit Product** | `edit_product_screen.dart` | Pre-populated editing form with validation and automatic `lastUpdated` timestamp refresh |
| **Product Details** | `product_details_screen.dart` | Full item specifications, stock breakdown, valuation, estimated days of supply, storage notes, and Edit / confirmed Delete actions |
| **Inventory Analysis** | `analysis_screen.dart` | Stock health percentage, stockout rate, monthly income, category valuation bars, and operational insights |
| **Authentication** | `auth_screen.dart` | Local Sign In / Sign Up and role selection (`Owner`, `Manager`, `Staff`) persisted via `SharedPreferences` |
| **About & Team** | `about_screen.dart` | Application overview and development team roster |

---

## Navigation Flow

```text
                       +---------------------------+
                       |      SplashScreen         |
                       |  In Stock Coffee Ledger   |
                       +-------------+-------------+
                                     |
                      (Auto-timer / Enter Workspace)
                                     v
             +-----------------------------------------------+
             |                  HomeScreen                   |
             |  KPIs, Stock Totals, Restock Alerts & Nav     |
             +--+---------------+---------------+--------+---+
                |               |               |        |
   [Login Icon] |  [Manage]     |  [Analysis]   |  [Add] | [Info Icon]
                v               v               v        v
         +------------+  +---------------+  +--------+  +---------------+
         | AuthScreen |  | InventoryList |  |Analysis|  |AddProductScrn |
         |LogIn/SignUp|  |Search/Filter/ |  | Screen |  | Create Record |
         |& Role Select|  | +/- Stock Adj |  |KPIs/Val|  +-------+-------+
         +-----+------+  +-------+-------+  +--------+          |
               |                 | (Tap Item)     (Tap + New)   | (Save)
               |                 v                              v
               |         +---------------+            +-----------------------+
               |         |ProductDetails |            | SharedPreferences     |
               |         | View Specs /  |            | (Products, Users,     |
               |         | Delete Confirm|            |  Session Role)        |
               |         +-------+-------+            +-----------------------+
               |                 | (Edit Icon)                   ^
               |                 v                               |
               |         +---------------+                       |
               |         |EditProductScrn|-----------------------+
               |         | Update Record |
               |         +---------------+
               |
               +-----------------------> +---------------+
                                         |  AboutScreen  |
                                         | Overview&Team |
                                         +---------------+
