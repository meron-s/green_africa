# 🌱 Green Africa Farm Ecosystem — Comprehensive Architecture & Technical Blueprint

> **System Overview & Technical Architecture Document**  
> *Repository Root Documentation: Covering Admin Portal, Backend REST & Real-time API, and Cross-Platform Mobile Application.*

---

## 📑 Table of Contents

1. [Executive Ecosystem Architecture](#1-executive-ecosystem-architecture)
2. [Ecosystem Interaction & Topology Diagram](#2-ecosystem-interaction--topology-diagram)
3. [Backend API Engine (`/Api`)](#3-backend-api-engine-api)
   - [3.1 Technology Stack & Runtime Configuration](#31-technology-stack--runtime-configuration)
   - [3.2 Middleware Architecture & Request Pipeline](#32-middleware-architecture--request-pipeline)
   - [3.3 Database Architecture & Complete ERD](#33-database-architecture--complete-erd)
   - [3.4 Complete REST API Catalog & Route Reference](#34-complete-rest-api-catalog--route-reference)
   - [3.5 Real-Time WebSockets Engine (Socket.io)](#35-real-time-websockets-engine-socketio)
4. [Admin & Merchant Web Portal (`/Admin`)](#4-admin--merchant-web-portal-admin)
   - [4.1 Architecture & Technology Stack](#41-architecture--technology-stack)
   - [4.2 Role-Based Access Hierarchy](#42-role-based-access-hierarchy)
   - [4.3 Screen & Route Architecture](#43-screen--route-architecture)
   - [4.4 Core Admin & Merchant Workflows](#44-core-admin--merchant-workflows)
5. [Cross-Platform Mobile Application (`/App`)](#5-cross-platform-mobile-application-app)
   - [5.1 Technology Stack & Architecture](#51-technology-stack--architecture)
   - [5.2 Multilingual Localization Engine (EN, AM, OM, SO)](#52-multilingual-localization-engine-en-am-om-so)
   - [5.3 Application State & Provider Graph](#53-application-state--provider-graph)
   - [5.4 Mobile Screen Hierarchy & Gatekeeper Flow](#54-mobile-screen-hierarchy--gatekeeper-flow)
6. [Cross-System End-to-End Workflows (Visual Sequences)](#6-cross-system-end-to-end-workflows-visual-sequences)
   - [6.1 Merchant Onboarding & KYC Document Approval](#61-merchant-onboarding--kyc-document-approval)
   - [6.2 Product Lifecycle & Moderation Pipeline](#62-product-lifecycle--moderation-pipeline)
   - [6.3 Product-Centric Real-Time Chat Sequence](#63-product-centric-real-time-chat-sequence)
   - [6.4 Order Checkout & Chapa Payment Gateway Flow](#64-order-checkout--chapa-payment-gateway-flow)
7. [Security, Performance & Caching Policies](#7-security-performance--caching-policies)
8. [Environment Configuration & Local Orchestration](#8-environment-configuration--local-orchestration)

---

## 1. Executive Ecosystem Architecture

**Green Africa Farm** is a unified digital agricultural marketplace bridging farmers, agricultural merchants, farm input suppliers, platform administrators, and retail/commercial buyers across East Africa.

The platform is designed around three tightly integrated sub-systems:

```
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│                                GREEN AFRICA FARM PLATFORM                               │
└─────────────────────────────────────────────────────────────────────────────────────────┘
        │                                    │                                    │
        ▼                                    ▼                                    ▼
┌──────────────────┐               ┌──────────────────┐               ┌──────────────────┐
│   Admin Portal   │               │  Backend Engine  │               │    Mobile App    │
│    (`Admin/`)    │               │     (`Api/`)     │               │     (`App/`)     │
├──────────────────┤               ├──────────────────┤               ├──────────────────┤
│ • React 18, Vite │               │ • Node.js Express│               │ • Flutter 3.x    │
│ • Tailwind CSS   │ ◄───────────► │ • PostgreSQL DB  │ ◄───────────► │ • Riverpod State │
│ • SuperAdmin Hub │   REST/WSS    │ • Socket.io Hub  │   REST/WSS    │ • Quad-Language  │
│ • Merchant Suite │               │ • Chapa Gateway  │               │ • In-App Chat    │
└──────────────────┘               └──────────────────┘               └──────────────────┘
```

### Core Value Pillars
- **Direct Agro-Commerce**: Merchants and agricultural producers establish dedicated virtual stores, list certified produce/supplies, and manage multi-tier product variations.
- **Strict Quality Moderation**: Every product passes through an administrative verification queue before being broadcasted to buyers on mobile devices.
- **Product-Centric Negotiation**: Buyers and sellers communicate in real time via a contextual Socket.io chat thread locked to specific products.
- **Localized Accessibility**: Fully localized into 4 key regional languages: **English**, **Amharic (አማርኛ)**, **Afaan Oromo**, and **Somali (Soomaali)**.

---

## 2. Ecosystem Interaction & Topology Diagram

```mermaid
flowchart TB
    subgraph Clients["Clients Layer"]
        MobileApp["📱 Flutter Mobile App<br/>(Android, iOS, Web)<br/>• Buyers & Farmers"]
        AdminWeb["💻 React Admin Portal<br/>(Vite + Tailwind)<br/>• SuperAdmins, Admins & Merchants"]
    end

    subgraph Gateway["API Gateway & Reverse Proxy Layer"]
        LoadBalancer["Express Application Server<br/>(Port 5000 / 0.0.0.0)<br/>• ETag Caching<br/>• Compression (Gzip lvl 6)<br/>• Morgan Logging<br/>• CORS Controls"]
    end

    subgraph Middlewares["Middleware Pipeline"]
        AuthMid["authMiddleware (JWT)"]
        RoleMid["Role Guard (admin / superAdmin / merchant)"]
        CacheMid["cacheMiddleware (In-Memory TTL)"]
        PaginateMid["paginationMiddleware"]
    end

    subgraph CoreServices["Backend Service Modules"]
        UserSvc["User & Auth Service"]
        ProdSvc["Product & Catalog Engine"]
        OrderSvc["Orders & Invoicing Service"]
        ChatSvc["Product Thread & Messaging Service"]
        StoreSvc["Multi-Merchant Store Service"]
        KycSvc["Document & KYC Verification"]
        PaymentSvc["Chapa Payment Service"]
        AnalyticsSvc["Financial & Activity Tracker"]
    end

    subgraph Realtime["Real-Time Engine"]
        SocketServer["Socket.io Server Engine<br/>• Room: chat_{threadId}<br/>• Room: user_{userId}"]
    end

    subgraph Persistence["Persistence & Storage Layer"]
        PG[("🐘 PostgreSQL Database<br/>• pgcrypto (UUIDs)<br/>• JSONB Columns<br/>• High-Perf Composite Indexes")]
        DiskStorage["📁 Static Media Storage<br/>• Multer: upload/images/<br/>• Cloudinary Sync Support"]
    end

    subgraph External["External Integrations"]
        ChapaAPI["💳 Chapa Payment Gateway<br/>(Telebirr, CBE, Cards)"]
    end

    MobileApp -->|HTTPS REST| LoadBalancer
    MobileApp -->|WSS Socket.io| SocketServer
    AdminWeb -->|HTTPS REST| LoadBalancer
    AdminWeb -->|WSS Socket.io| SocketServer

    LoadBalancer --> AuthMid --> RoleMid --> CacheMid --> PaginateMid
    PaginateMid --> CoreServices

    ChatSvc <--> SocketServer
    PaymentSvc <--> ChapaAPI

    CoreServices --> PG
    CoreServices --> DiskStorage
```

---

## 3. Backend API Engine (`/Api`)

### 3.1 Technology Stack & Runtime Configuration

| Component | Technology | Description |
|---|---|---|
| **Runtime** | Node.js (v18+ recommended) | High-concurrency event-driven JavaScript engine |
| **Framework** | Express.js 4.x | Fast, unopinionated HTTP routing layer |
| **Database** | PostgreSQL 14+ | Relational store with JSONB, native UUID generator |
| **Real-time Bus** | Socket.io 4.x | Bidirectional WebSocket engine with event fallback |
| **Authentication** | JWT + Cookie Parser | Stateless Bearer token verification & refresh cookies |
| **Storage Engine** | Multer + Local Disk / Cloudinary | Multi-part file upload handler with extension filtering |
| **Payment Gateway** | Chapa API | Secure Ethiopian digital currency & card processor |
| **Compression** | `compression` | Level 6 gzip compression thresholded at 1KB |

---

### 3.2 Middleware Architecture & Request Pipeline

```mermaid
sequenceDiagram
    autonumber
    actor Client as Flutter / Admin Web
    participant Server as Express App (server.js)
    participant ETag as ETag & Compression
    participant Cache as Cache Middleware
    participant Auth as Auth & Role Guard
    participant Controller as Business Controller
    participant DB as PostgreSQL DB

    Client->>Server: HTTP Request (Headers + Body + JWT)
    Server->>ETag: Inspect If-None-Match & Gzip headers
    Server->>Cache: Check In-Memory Route Cache (URL + Query)
    alt Cache Hit
        Cache-->>Client: 200 OK (Instant Memory Cache Response)
    else Cache Miss
        Server->>Auth: Validate Bearer Token / Refresh Cookie
        alt Authentication / Role Rejected
            Auth-->>Client: 401 Unauthorized / 403 Forbidden
        else Authenticated
            Auth->>Controller: req.user attached (id, role)
            Controller->>DB: Execute parameterized SQL query
            DB-->>Controller: SQL Result Sets
            Controller->>Cache: Store response in cache (TTL 60-300s)
            Controller-->>Client: 200 OK JSON Payload
        end
    end
```

---

### 3.3 Database Architecture & Complete ERD

The database runs on PostgreSQL with native `UUID` primary keys powered by the `pgcrypto` extension. Rich metadata (ratings, images, logs, transaction payloads) are modeled using structured `JSONB`.

```mermaid
erDiagram
    users ||--o{ stores : "owns"
    users ||--o{ products : "postedby"
    users ||--o{ orders : "places"
    users ||--o{ carts : "owns"
    users ||--o{ wishlists : "saves"
    users ||--o{ activity_logs : "triggers"
    users ||--o{ notifications : "receives"
    users ||--o{ documents : "submits"
    users ||--o{ chat_threads : "participates_as_customer"
    users ||--o{ chat_threads : "participates_as_merchant"

    stores ||--o{ products : "contains"
    products ||--o{ carts : "item_in"
    products ||--o{ wishlists : "item_in"
    products ||--o{ chat_threads : "subject_of"

    chat_threads ||--o{ chat_messages : "contains"
    orders ||--o{ notifications : "generates"

    users {
        uuid id PK
        text firstname
        text lastname
        text email UK
        text mobile UK
        text password
        text role "user | merchant | admin | superAdmin"
        boolean is_active
        boolean is_blocked
        boolean is_email_verified
        jsonb wishlist
        jsonb profile_picture
        timestamptz created_at
    }

    stores {
        uuid id PK
        text store_id UK
        text store_name
        uuid owner_id FK
        text address
        timestamptz created_at
    }

    products {
        uuid id PK
        text title
        text slug UK
        text description
        numeric price
        numeric old_price
        text category
        text subcategory
        integer quantity
        integer sold
        uuid postedbyuserid FK
        uuid store FK
        text product_approved "pending | approved | rejected"
        jsonb rejection_reason
        jsonb images
        jsonb ratings
        numeric totalrating
        timestamptz created_at
    }

    orders {
        uuid id PK
        uuid user_id FK
        text first_name
        text last_name
        text email
        text phone_number
        text address
        text city
        text country
        text tx_ref
        jsonb cart
        jsonb payment_info
        numeric total_price
        numeric total_price_after_discount
        text order_status "pending | assigned | completed | cancelled"
        uuid assigned_to FK
        timestamptz paid_at
    }

    chat_threads {
        uuid id PK
        uuid customer_id FK
        uuid merchant_id FK
        uuid product_id FK
        text last_message_text
        timestamptz last_message_at
        boolean is_active
        boolean is_blocked
        timestamptz created_at
    }

    chat_messages {
        uuid id PK
        uuid thread_id FK
        uuid sender_id FK
        uuid product_id FK
        text message_text
        text message_type "text | image | offer"
        text media_url
        boolean is_read
        boolean is_delivered
        timestamptz read_at
        timestamptz created_at
    }

    documents {
        uuid id PK
        text tin_number
        jsonb images
        jsonb id_card_images
        text status "pending | approved | rejected"
        uuid postedbyuserid FK
        timestamptz created_at
    }

    promotions {
        uuid id PK
        text code UK
        text discount_type "percentage | fixed"
        numeric amount
        timestamptz expiration_date
        jsonb product_ids
        boolean active
        uuid created_by FK
    }
```

---

### 3.4 Complete REST API Catalog & Route Reference

#### A. User & Authentication Endpoints (`/api/user`)
| Method | Path | Auth / Role | Cache TTL | Description |
|---|---|---|---|---|
| `POST` | `/api/user/register` | Public | None | Web registration (customer/merchant) |
| `POST` | `/api/user/appRegister` | Public | None | Mobile registration with SMS/OTP readiness |
| `POST` | `/api/user/verify-email` | Public | None | Verifies email via OTP token |
| `POST` | `/api/user/login` | Public | None | Returns JWT token, user payload & sets cookie |
| `POST` | `/api/user/google-login` | Public | None | OAuth social authentication |
| `POST` | `/api/user/forgot-password` | Public | None | Triggers password reset OTP |
| `POST` | `/api/user/verify-otp` | Public | None | Validates reset OTP code |
| `POST` | `/api/user/reset-password` | Public | None | Commits new password via verified token |
| `GET` | `/api/user/refresh` | Cookie | None | Generates new Access Token via Refresh Token |
| `GET` | `/api/user/logout` | Auth | None | Clears refresh tokens and cookies |
| `GET` | `/api/user/all-users` | Public / Admin | 120s | Lists all users with pagination |
| `GET` | `/api/user/userList` | Public / Admin | 180s | Filters users by role query parameter |
| `GET` | `/api/user/userCounts` | Public / Admin | 180s | Dashboard counts of users, merchants, admins |
| `PUT` | `/api/user/edit-user` | Auth | None | Updates user name, mobile, avatar |
| `PUT` | `/api/user/save-address` | Auth | None | Saves primary shipping/delivery address |
| `PUT` | `/api/user/:role/:id/status` | SuperAdmin / Admin | None | Activates, deactivates or blocks accounts |

#### B. Product Engine Endpoints (`/api/product`)
| Method | Path | Auth / Role | Cache TTL | Description |
|---|---|---|---|---|
| `GET` | `/api/product` | Public | 180s | All approved products (filterable, paginated) |
| `GET` | `/api/product/:id` | Public | 300s | Single product details with reviews & store info |
| `POST` | `/api/product` | Merchant / Admin | None | Creates a new product listing (default: pending) |
| `PUT` | `/api/product/:id` | Merchant / Admin | None | Updates product details, stock, pricing |
| `DELETE` | `/api/product/:id` | Merchant / Admin | None | Removes product listing |
| `GET` | `/api/product/admin/stats` | Admin / SuperAdmin | 60s | Product inventory & category analytics |
| `GET` | `/api/product/NotApproved` | SuperAdmin | 60s | Queue of products awaiting moderation |
| `GET` | `/api/product/Rejected` | SuperAdmin / Merchant | 60s | List of rejected products with reasons |
| `GET` | `/api/product/recent` | Public | 180s | Newly added harvest & market items |
| `GET` | `/api/product/store/:id` | Public | 180s | All products associated with a specific store |
| `GET` | `/api/product/AllProduct/:id`| Merchant / Admin | 120s | Products owned by a specific merchant |
| `PUT` | `/api/product/rating` | Auth | None | Submits product rating & review comment |

#### C. Real-Time Chat & Thread Endpoints (`/api/chat`)
| Method | Path | Auth / Role | Cache TTL | Description |
|---|---|---|---|---|
| `POST` | `/api/chat/thread/start` | Auth | None | Creates or retrieves thread for (Customer + Merchant + Product) |
| `GET` | `/api/chat/thread/:threadId` | Auth | None | Fetches single thread metadata |
| `GET` | `/api/chat/thread/:threadId/messages` | Auth | None | Paginated message history for a specific thread |
| `POST` | `/api/chat/thread/:threadId/message` | Auth | None | Sends message & broadcasts via Socket.io |
| `GET` | `/api/chat/my-chats` | Auth | None | List of active conversations for logged-in user |
| `GET` | `/api/chat/admin/chats` | Admin / SuperAdmin | None | Comprehensive chat overview for moderation |
| `GET` | `/api/chat/admin/stats` | Admin / SuperAdmin | None | Metrics on response times and active rooms |
| `GET` | `/api/chat/unread-count` | Auth | None | Global unread message count for notification badges |

#### D. Orders, Cart & Payment Endpoints (`/api/cart`, `/api/user`, `/api/payment`)
| Method | Path | Auth / Role | Description |
|---|---|---|---|
| `POST` | `/api/cart` | Auth | Adds item to user cart |
| `GET` | `/api/cart` | Auth | Retrieves user's active cart with calculated totals |
| `DELETE` | `/api/user/delete-product-cart/:id` | Auth | Removes single item from cart |
| `DELETE` | `/api/user/empty-cart` | Auth | Clears user cart |
| `GET` | `/api/user/getmyorders` | Auth | Customer's order history and statuses |
| `GET` | `/api/user/getallorders` | Admin / SuperAdmin | Global orders list with status filters |
| `PUT` | `/api/user/updateOrder/:id` | Admin / SuperAdmin | Updates order status (`assigned`, `delivered`, etc.) |
| `POST` | `/api/payment/initialize` | Auth | Initiates Chapa payment transaction & returns checkout URL |
| `GET` | `/api/payment/verify` | Auth | Verifies Chapa transaction status via `tx_ref` |

#### E. Management & Support Endpoints
- **Stores (`/api/store`)**: `POST /`, `GET /`, `GET /:id`, `GET /storeList/:id`, `PUT /:id`, `DELETE /:id`
- **KYC Documents (`/api/document`)**: `POST /` (submit TIN & ID), `GET /` (list documents), `PUT /:id` (SuperAdmin approve/reject)
- **Promotions (`/api/promotion`)**: `POST /`, `GET /`, `GET /:id`, `PUT /:id`, `DELETE /:id`
- **Coupons (`/api/coupon`)**: `POST /`, `GET /`, `GET /:id`, `DELETE /:id`
- **Activity Logs (`/api/activity`)**: `GET /` (Admin audit trail), `GET /:id`
- **Issue Reports (`/api/report`)**: `POST /`, `GET /`, `PUT /:id`, `DELETE /:id`

---

### 3.5 Real-Time WebSockets Engine (Socket.io)

The real-time engine (`/Api/socket/chatSocket.js`) manages product-centric conversations between customers on mobile and merchants on the web portal:

```mermaid
stateDiagram-v2
    [*] --> Connected: Client connects with JWT
    Connected --> JoinedUserRoom: socket.join("user_" + userId)
    JoinedUserRoom --> JoinedThreadRoom: socket.emit("join_thread", threadId)
    JoinedThreadRoom --> MessageExchanged: socket.emit("send_message", payload)
    MessageExchanged --> MessagePersisted: Stored to PostgreSQL (chat_messages)
    MessagePersisted --> Broadcasted: io.to("thread_" + threadId).emit("new_message")
    Broadcasted --> ReadReceiptSent: socket.emit("message_read")
    ReadReceiptSent --> UpdatedDB: UPDATE chat_messages SET is_read = TRUE
    UpdatedDB --> [*]: Disconnected
```

**Key Socket Events:**
- `connection`: Authenticates socket connection.
- `join_thread`: Subscribes socket to room `thread_{threadId}`.
- `send_message`: Emits text/media payload, creates DB record, triggers push/in-app alert.
- `new_message`: Delivered to all recipients in the thread room.
- `typing` / `stop_typing`: Displays typing indicator in chat screen.
- `mark_read`: Updates delivery status and read receipts.

---

## 4. Admin & Merchant Web Portal (`/Admin`)

### 4.1 Architecture & Technology Stack

- **Build System**: Vite 5.x with fast HMR.
- **Frontend Core**: React 18 with functional components and hooks.
- **Routing**: React Router DOM v6 with code-splitting via `React.lazy` and custom `<PageSkeleton />` fallbacks.
- **Styling**: Tailwind CSS + Custom CSS Design System (custom Green & Orange color palette matching agricultural branding).
- **State Management**: Redux Toolkit slices (`authSlice`, `productSlice`, `orderSlice`, `chatSlice`).

---

### 4.2 Role-Based Access Hierarchy

```mermaid
graph TD
    Public[Public Visitors] --> Landing[Landing Page /]
    Public --> Login[Login Portal /login]
    Public --> MerchantReg[Merchant Self-Signup]

    Login --> RoleCheck{User Role in Token}

    RoleCheck -->|Role: superAdmin| SuperAdminHub[/superAdmin/*]
    RoleCheck -->|Role: admin| AdminHub[/admin/*]
    RoleCheck -->|Role: merchant| MerchantHub[/admin/* or /merchant/*]

    subgraph SuperAdminHub[SuperAdmin Privileges]
        SA_Dash[Ecosystem Overview Dashboard]
        SA_Approve[Product Verification Queue]
        SA_KYC[Merchant Document KYC Review]
        SA_Audit[Full Admin Activity Logs]
        SA_Pkg[Subscription Packages Setup]
        SA_Revenue[Global Sales & Revenue Reports]
    end

    subgraph AdminHub[Admin & Merchant Capabilities]
        M_Dash[Merchant Dashboard]
        M_Stores[Store & Branch Management]
        M_Products[Product Inventory & Images]
        M_Orders[Order Fulfillment & Status Updates]
        M_Chat[Real-Time Customer Chat Hub]
        M_Promos[Promotions & Coupon Engine]
    end
```

---

### 4.3 Screen & Route Architecture

```
/ (LandingPage)
├── /login (Authentication)
├── /ForgotPassword & /reset-password
│
├── /admin (Admin & Merchant Workspace - PrivateRoutes: ["admin", "merchant"])
│   ├── /admin (Dashboard KPI metrics)
│   ├── /admin/list-product (Inventory overview)
│   ├── /admin/product (Add / edit product with image uploader)
│   ├── /admin/Add-Store & /admin/list-Store (Store creation & branches)
│   ├── /admin/list-category & /admin/list-subcategory (Taxonomy configuration)
│   ├── /admin/coupon-list & /admin/coupon (Discount campaigns)
│   ├── /admin/customers (Registered customer directory)
│   ├── /admin/enquiries (Customer support ticket view)
│   ├── /admin/blog-list & /admin/blog (Educational farming articles)
│   └── /admin/chat (Live real-time messaging with buyers)
│       ├── /admin/chat/customer/:customerId (Customer's products)
│       └── /admin/chat/thread/:threadId (Active chat thread room)
│
└── /superAdmin (SuperAdmin Control Center - PrivateRoutes: ["superAdmin"])
    ├── /superAdmin (Master User & Financial Count)
    ├── /superAdmin/approve_product (Product Moderation Queue)
    ├── /superAdmin/Verify_doc (Merchant TIN & ID KYC Verification)
    ├── /superAdmin/merchantList (All merchants & store links)
    ├── /superAdmin/Admin_Activity & /superAdmin/merchantActivity (Audit Logs)
    ├── /superAdmin/List-package & /superAdmin/Package (Tiered merchant fees)
    ├── /superAdmin/Sales_Revenue_Reports (Gross market volume & commissions)
    └── /superAdmin/register (Provision internal admin accounts)
```

---

### 4.4 Core Admin & Merchant Workflows

#### Product Moderation Workflow
```mermaid
flowchart LR
    A[Merchant creates Product] --> B[Saved as 'pending']
    B --> C{SuperAdmin reviews in /approve_product}
    C -->|Approved| D[Status: 'approved'<br/>Visible in Mobile App]
    C -->|Rejected| E[Status: 'rejected'<br/>Feedback logged in rejection_reason]
    E --> F[Merchant edits & resubmits]
    F --> B
```

---

## 5. Cross-Platform Mobile Application (`/App`)

### 5.1 Technology Stack & Architecture

- **Framework**: Flutter 3.x with Dart (null safety enabled).
- **Architecture**: Feature-First Clean Architecture (`core/`, `features/`, `l10n/`).
- **State Management**: Riverpod (`ConsumerStatefulWidget`, `StateNotifierProvider`, `FutureProvider`).
- **Styling & Design System**: Material 3 styled with `AppColors.brandOrange` (#F97316), `AppColors.brandGreen` (#15803D), and `AppColors.slate50` (#F8FAFC).
- **Typography**: Google Fonts (`Inter` / `Outfit`).

---

### 5.2 Multilingual Localization Engine (EN, AM, OM, SO)

The app provides native multilingual capability across East Africa with 4 dedicated `.arb` catalogs:

```
App/lib/l10n/
├── app_en.arb   --> English (Default)
├── app_am.arb   --> Amharic (አማርኛ)
├── app_om.arb   --> Afaan Oromoo
└── app_so.arb   --> Soomaali
```

Managed via `localeProvider`, which persists user language selection across restarts and dynamically switches all UI labels, navigation buttons, error states, and currency placeholders without requiring an app reload.

---

### 5.3 Application State & Provider Graph

```mermaid
graph TD
    Root[ProviderScope (GreenAfricaApp)] --> LocaleProv[localeProvider<br/>Locale State: en, am, om, so]
    Root --> NavProv[bottomNavIndexProvider<br/>Index: 0..4]
    Root --> WishlistProv[savedProductsProvider / wishlistProvider<br/>List of Saved Product UUIDs]
    Root --> CartProv[cartProvider<br/>Cart Items, Total, Discounts]
    Root --> AuthProv[authProvider<br/>User Profile, Token, Gatekeeper]
    Root --> HomeProv[homeBannerProvider & freshHarvestProvider<br/>Products, Flash Deals, Ads]
    Root --> ChatProv[chatThreadProvider<br/>Active Thread, Messages, Socket Stream]
```

---

### 5.4 Mobile Screen Hierarchy & Gatekeeper Flow

The Flutter app employs intelligent **Gatekeeper Screens** for protected actions (Cart, Chat, Profile), gracefully prompting the user to log in or register before resuming their original intent:

```mermaid
graph TD
    BottomNav[Bottom Navigation Bar] --> Tab0[0: Home Page]
    BottomNav --> Tab1[1: Category Page]
    BottomNav --> Tab2[2: Saved Items]
    BottomNav --> Tab3[3: Chat Gatekeeper]
    BottomNav --> Tab4[4: Profile Gatekeeper]

    Tab0 --> HomeView[Home Screen<br/>• Auto-sliding promotional banners<br/>• Quick categories<br/>• Fresh Harvest grid<br/>• Seasonal discount cards]
    Tab0 --> Search[Search & Filter Modal]
    Tab0 --> Drawer[Harvest Picks Drawer]

    Tab1 --> CatView[Category Browser<br/>• Main category pills<br/>• Subcategory chips<br/>• Price range filter]

    Tab2 --> WishlistView[Saved / Wishlist Screen<br/>• Quick move to cart<br/>• Offline cache sync]

    Tab3 --> CheckAuthChat{User Logged In?}
    CheckAuthChat -->|No| LoginPromptChat[Login / Register Screen]
    CheckAuthChat -->|Yes| ChatListView[Chat List Screen<br/>Active conversations per product]
    ChatListView --> ChatRoomView[Chat Room Screen<br/>Real-time Socket.io messages]

    Tab4 --> CheckAuthProf{User Logged In?}
    CheckAuthProf -->|No| LoginPromptProf[Login / Register Screen]
    CheckAuthProf -->|Yes| ProfileView[User Profile<br/>• My Orders tracker<br/>• Saved addresses<br/>• Language Switcher<br/>• Support & Security]

    HomeView --> ProductDetail[Product Detail Page]
    ProductDetail --> AddToCart[Add to Cart]
    ProductDetail --> StartChat[Chat with Merchant Button]
    StartChat --> CheckAuthChat

    AddToCart --> CartGatekeeper{User Logged In?}
    CartGatekeeper -->|No| LoginPromptCart[Login Prompt]
    CartGatekeeper -->|Yes| CartScreen[Cart Screen & Checkout]
    CartScreen --> ChapaPay[Chapa Webview / Direct Payment]
```

---

## 6. Cross-System End-to-End Workflows (Visual Sequences)

### 6.1 Merchant Onboarding & KYC Document Approval

```mermaid
sequenceDiagram
    autonumber
    actor Merchant as Merchant
    participant Web as Admin Portal (React)
    participant API as Node.js API
    participant Storage as File Storage (Multer)
    participant DB as PostgreSQL
    actor SuperAdmin as Super Admin

    Merchant->>Web: Fill Registration Form (/register)
    Web->>API: POST /api/user/register (role: 'merchant')
    API->>DB: INSERT INTO users (role='merchant', is_active=true)
    DB-->>API: User UUID
    API-->>Web: Registration Successful

    Merchant->>Web: Upload Business Documents (TIN, Gov ID)
    Web->>API: POST /api/document (Multipart form)
    API->>Storage: Save images to upload/images/
    API->>DB: INSERT INTO documents (status='pending', tin_number, images)
    DB-->>API: Document ID
    API-->>Web: Documents Submitted for Review

    SuperAdmin->>Web: Open /superAdmin/Verify_doc
    Web->>API: GET /api/document
    API->>DB: SELECT * FROM documents WHERE status='pending'
    DB-->>API: Pending Documents List
    API-->>Web: Render Document Cards & Image Previews

    SuperAdmin->>Web: Click "Approve Merchant"
    Web->>API: PUT /api/document/:id { status: 'approved' }
    API->>DB: UPDATE documents SET status='approved'
    API->>DB: UPDATE users SET is_verified=true WHERE id=owner
    API-->>Web: Merchant Verified
```

---

### 6.2 Product Lifecycle & Moderation Pipeline

```mermaid
sequenceDiagram
    autonumber
    actor Merchant as Merchant
    participant Web as Admin Portal
    participant API as Backend API
    participant DB as PostgreSQL
    actor SuperAdmin as Super Admin
    actor Buyer as Mobile App User

    Merchant->>Web: Enter Product (Title, Price, Store, Images)
    Web->>API: POST /api/product
    API->>DB: INSERT INTO products (product_approved='pending')
    DB-->>API: Product Record
    API-->>Web: Product Saved (Under Review)

    Note over Buyer: Product NOT visible in Mobile App

    SuperAdmin->>Web: Visits /superAdmin/approve_product
    Web->>API: GET /api/product/NotApproved
    API->>DB: SELECT * FROM products WHERE product_approved='pending'
    DB-->>API: Pending List
    API-->>Web: Display Product for Review

    alt Approved
        SuperAdmin->>Web: Click "Approve"
        Web->>API: PUT /api/product/:id { product_approved: 'approved' }
        API->>DB: UPDATE products SET product_approved='approved'
        API-->>Web: Product Published
        Buyer->>API: GET /api/product (from Mobile App)
        API-->>Buyer: Returns newly approved product in feed
    else Rejected
        SuperAdmin->>Web: Click "Reject" with Reason
        Web->>API: PUT /api/product/:id { product_approved: 'rejected', rejection_reason: '...' }
        API->>DB: UPDATE products SET product_approved='rejected'
        API-->>Web: Product Rejected
        Merchant->>Web: Views feedback in /merchant/RejectedProduct
    end
```

---

### 6.3 Product-Centric Real-Time Chat Sequence

```mermaid
sequenceDiagram
    autonumber
    actor Buyer as Mobile App User
    participant Mobile as Flutter App
    participant Socket as Socket.io Server
    participant API as Express API
    participant DB as PostgreSQL
    participant Web as Admin Portal
    actor Merchant as Merchant

    Buyer->>Mobile: Tap "Chat with Seller" on Product Screen
    Mobile->>API: POST /api/chat/thread/start { customerId, merchantId, productId }
    API->>DB: SELECT or INSERT INTO chat_threads
    DB-->>API: threadId
    API-->>Mobile: { threadId, productInfo, messages: [] }

    Mobile->>Socket: emit("join_thread", threadId)
    Merchant->>Socket: (Admin portal listens on user_{merchantId})

    Buyer->>Mobile: Type "Is this bulk honey available for delivery?"
    Mobile->>Socket: emit("send_message", { threadId, text, productId, senderId })
    Socket->>DB: INSERT INTO chat_messages (thread_id, sender_id, message_text)
    DB-->>Socket: Saved Message Object
    Socket-->>Mobile: emit("new_message", savedMsg) [Instant Echo]
    Socket-->>Web: emit("new_message", savedMsg) [Real-time delivery to Merchant]

    Merchant->>Web: Opens chat room and replies "Yes, ready for dispatch!"
    Web->>Socket: emit("send_message", { threadId, text: "Yes, ready...", senderId: merchantId })
    Socket->>DB: INSERT INTO chat_messages (...)
    Socket-->>Mobile: emit("new_message", replyMsg)
    Mobile->>Buyer: Display Message Bubble & Notification
```

---

### 6.4 Order Checkout & Chapa Payment Gateway Flow

```mermaid
sequenceDiagram
    autonumber
    actor Buyer as Mobile Buyer
    participant App as Flutter Mobile App
    participant API as Backend API Engine
    participant Chapa as Chapa Payment Gateway
    participant DB as PostgreSQL
    participant Admin as Admin Portal

    Buyer->>App: Proceed to Checkout (Cart Items + Shipping Address)
    App->>API: POST /api/payment/initialize { amount, currency: 'ETB', email, first_name }
    API->>Chapa: POST https://api.chapa.co/v1/transaction/initialize
    Chapa-->>API: { status: 'success', checkout_url, tx_ref }
    API-->>App: { checkout_url, tx_ref }

    App->>Buyer: Open Chapa Secure Checkout (Telebirr / CBE / Card)
    Buyer->>Chapa: Authorize Payment
    Chapa-->>App: Redirect to Return URL (Success)

    App->>API: GET /api/payment/verify?tx_ref=...
    API->>Chapa: GET https://api.chapa.co/v1/transaction/verify/:tx_ref
    Chapa-->>API: { status: 'success', payment_details }

    API->>DB: INSERT INTO orders (user_id, cart, tx_ref, order_status='pending', total_price)
    API->>DB: DELETE FROM carts WHERE user_id = :userId
    API->>DB: INSERT INTO notifications (for merchant & buyer)
    API-->>App: 200 OK Order Confirmation

    Admin->>API: GET /api/user/getallorders
    API-->>Admin: New Order displayed for dispatch
```

---

## 7. Security, Performance & Caching Policies

### Security Safeguards
1. **Password Hashing**: Passwords stored via `bcrypt` with salt rounds.
2. **Role Authorization Guard**: Endpoints enforced by role (`isAdmin`, `isSuperAdminOrAdmin`, `isAdminSuperAdminOrMerchant`).
3. **Database Injection Protection**: Parameterized queries across all PostgreSQL repository executions.
4. **CORS Whitelisting**: Strict origin controls defined in `/Api/configure/cors.js`.
5. **Cookie Security**: HTTP-only refresh tokens preventing XSS extraction.

### Performance & Scalability
1. **Response Compression**: Gzip compression applied at level 6 for all payloads exceeding 1KB.
2. **In-Memory Route Caching**:
   - `300s (5 min)`: Product details, Category counts, Yearly orders.
   - `180s (3 min)`: Catalog listings, store products, user lists.
   - `60s (1 min)`: Moderation queues, admin metrics, unread counts.
3. **HTTP ETags**: ETag computation prevents redundant data transmission (`304 Not Modified`).
4. **Database Indexing**:
   - `idx_products_category`, `idx_products_approved`, `idx_products_created`
   - `idx_orders_user_id`, `idx_orders_status`
   - `idx_chat_messages_thread_id`, `idx_activity_logs_timestamp`

---

## 8. Environment Configuration & Local Orchestration

### 8.1 Environment Variables Matrix

#### Backend (`/Api/.env`)
```env
PORT=5000
HOST=0.0.0.0
DB_USER=postgres
DB_PASSWORD=your_password
DB_HOST=localhost
DB_PORT=5432
DB_NAME=green_africa_farm
JWT_SECRET=your_super_jwt_secret_key
CHAPA_SECRET_KEY=CHASECK_TEST-xxxxxxxxxxxx
CLIENT_URLS=http://localhost:3000,http://localhost:5173
```

#### Admin Portal (`/Admin/.env`)
```env
VITE_API_BASE_URL=http://localhost:5000/api
VITE_SOCKET_URL=http://localhost:5000
```

#### Mobile App (`/App/.env`)
```env
API_BASE_URL=http://10.0.2.2:5000/api
SOCKET_URL=http://10.0.2.2:5000
APP_NAME=Green Africa Farm
```
*(Note: Use `10.0.2.2` for Android Emulator, `localhost` for iOS Simulator or Web, or your LAN IP for physical device testing).*

---

### 8.2 Service Execution Guide

```bash
# 1. Start PostgreSQL Database
# Ensure PostgreSQL is running on port 5432 with database 'green_africa_farm'

# 2. Launch Backend API Engine
cd Api
npm install
node server.js
# Output: Server running on 0.0.0.0:5000

# 3. Launch Admin Web Dashboard
cd Admin
npm install
npm run dev
# Output: Local: http://localhost:5173/

# 4. Launch Flutter Mobile App
cd App
flutter pub get
flutter run
# Or test in browser:
flutter run -d chrome
```

---

*Document compiled and verified for the **Green Africa Farm** project ecosystem.*
