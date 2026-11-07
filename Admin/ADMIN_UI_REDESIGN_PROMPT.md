# Green Africa Farm — Admin UI Redesign Prompt (Full Coverage)

Use this prompt with a coding agent or designer-engineer. It is grounded in the real `Admin` codebase at:

`C:\Users\For you\OneDrive\Desktop\folders\website\NEXT_JS_PROJECTS\Green_Africa_Farm\Admin`

Stack: **Vite + React 18 + React Router v6 + Redux Toolkit + Ant Design 5 + Tailwind 3 + Axios + Socket.io**. Package name: `admin-react`. Dev server: port **3000**. API via `REACT_APP_API_URL` / `VITE_REACT_APP_API_URL` (default `http://localhost:4000/api/`).

---

## Mission

Redesign the **entire Admin application UI** into a premium, modern, cohesive **green-first** agricultural dashboard that feels as polished as top SaaS admin panels (Linear / Vercel / Stripe Dashboard quality), while staying true to **Green Africa Farm** branding.

Goals:
1. One unified design system across **Admin**, **Super Admin**, **Merchant** layouts, auth screens, and Chat.
2. Green is the hero color (not orange-first, not leftover blue).
3. Every page type (dashboard, list/table, form/create-edit, detail/view, chat, auth) shares the same chrome, spacing, typography, and component patterns.
4. Keep **all existing routes, roles, Redux slices, and API behavior**. This is a **UI/UX pass**, not a backend rewrite.
5. Prefer extending existing files (`src/styles/adminLayout.css`, `src/styles/customTable.css`, layouts, shared components) over inventing a parallel design system.

**Out of scope (unless you have extra time):** full marketing rewrite of public `LandingPage.js` (already has its own style notes). Still apply shared tokens if you touch shared CSS carefully so storefront rem root (`html 62.5%`) does not break — admin already scopes resets under `.admin-shell`.

---

## Brand & design tokens (required)

Lock these as CSS variables on `.admin-shell` (and Ant Design `ConfigProvider` theme if you add one):

| Token | Value | Use |
|-------|-------|-----|
| `--gaf-green-950` | `#09130e` | Sidebar / dark chrome (already used in MainLayout) |
| `--gaf-green-900` | `#1B4332` | Primary brand, active states, primary buttons |
| `--gaf-green-700` | `#2D6A4F` | Hover, secondary emphasis, links |
| `--gaf-green-100` | `#E8F5EF` | Soft surfaces, row hover, chips |
| `--gaf-green-50` | `#F2F4F0` | Page background alt |
| `--gaf-orange-600` | `#D97706` | Accent only (badges, notifications, Edit actions) |
| `--gaf-orange-700` | `#b45309` | Accent hover |
| `--gaf-bg` | `#F7F8F5` | Main content background |
| `--gaf-surface` | `#FFFFFF` | Cards / panels |
| `--gaf-border` | `rgba(27, 67, 50, 0.10)` | Borders |
| `--gaf-text` | `#172033` | Body |
| `--gaf-text-muted` | `#64748b` | Secondary text |
| `--gaf-danger` | keep current red for Delete |

Fonts (already loaded in `index.html`): **Inter** for UI; keep display fonts off admin chrome (reserve serif/display for landing only). Existing admin type scale in `adminLayout.css` (`--admin-text-*`) should be reused/refined, not discarded.

Radius: cards `16–24px`, controls `10–12px`, pills `999px`. Shadows: soft, green-tinted, not heavy gray.

**Ant Design theme:** set `colorPrimary: #1B4332`, success/green aligned, wire `borderRadius`, and override Table/Pagination/Menu via CSS already started in `adminLayout.css` + `customTable.css`. Kill remaining blue (`#3b82f6`, `#60a5fa`, `blue-*` Tailwind) everywhere in admin shells.

---

## Global chrome (do first)

### Layouts to update in lockstep
1. `src/components/MainLayout.js` — role **admin** (`/admin/*`)
2. `src/components/SuperAdminMainLayout.js` — role **superAdmin** (`/superAdmin/*`)
3. `src/components/merchantMainLayout.js` — merchant chrome (ensure visual parity even if some merchant routes are incomplete in `App.js`)

### Shell requirements (all three)
- Dark green sidebar (`#09130e`) with logo (collapsed icon / expanded horizontal logo already imported).
- Active item: green gradient `#1B4332 → #2D6A4F` + **orange left accent bar** (per existing theme docs).
- Hover: translucent green, not blue.
- Sticky header: menu toggle, page context, marketplace/home link, notification bell (orange badge), user avatar green gradient + role chip, profile entry.
- Mobile: Drawer menu matching desktop styles (`adminLayout.css`).
- Content area: soft `#F7F8F5` background, consistent padding, white card wrappers.
- Toastify / Ant notifications: green success, orange info/warn, red error — no default blue flash.

### Exact Admin sidebar IA (MainLayout) — restyle every item
- Back to Home (`/`)
- Dashboard (`""` → `/admin`)
- Messages (`chat`)
- Customers (`customers`)
- Catalog ▸ Add Product, Product List, Add store, Store List, Category, Category List, Subcategory, subcategory List
- Marketing ▸ Add Coupon, Coupon List
- Ads ▸ Post Ads, Ad Lists, Add Ads Category, Ads Category List, Add Ads Subcategory, Ads subcategory List
- FAQ (`enquiries`)
- Sign Out

### Exact Super Admin sidebar IA — same visual language
- Back to Home, Dashboard, Messages
- Create new User ▸ Create (`register`), User List (`customers`)
- Manage User ▸ Admin / Admin Activity / Admin List; Merchant / Merchant List / Merchant Activity; Verify Documents
- Package ▸ Add New Package, List Of Package
- Product ▸ Approve Product
- Catalog / Marketing / Ads / FAQ / Sign Out (same child labels as admin)

### Merchant sidebar IA
- Back to Home, Dashboard, Messages (dynamic label), Catalog (Add Product, Product List), Orders, Enquiries, Sign Out

Also update shared pieces: `Skeletons.js`, `CustomModal.js`, `CustomInput.js`, `StatusPill.js`, `TableScrollWrapper.js`, `AnimatedStat.js`, `ImageModel.js`, `GoogleAuthButton.js`.

---

## Shared page patterns (apply on EVERY screen)

### A. List / table pages
Structure:
1. Page header: title + short subtitle + primary CTA (green) + optional secondary
2. Filter bar: search, selects, date range — white card, compact
3. Data table: Ant `Table` inside `TableScrollWrapper`, uppercase muted column headers, green sorter active, green pagination, green row hover (`customTable.css`)
4. Row actions: View = green, Edit = orange, Delete = red (icon buttons with soft hover backgrounds)
5. Empty state: illustration/icon + copy + CTA
6. Loading: use existing `PageSkeleton` / table skeleton — green accent spinner (chat currently uses orange-heavy loading; align to green)

**List pages to cover (admin root `src/pages/`):**
`Productlist.js`, `Categorylist.js`, `subCategorylist.js`, `Customers.js`, `Couponlist.js`, `Bloglist.js`, `Blogcatlist.js`, `bSubcategoryList.js`, `Enquiries.js`, `Orders.js`, `Brandlist.js`, `Colotlist.js` (typo filename — keep file name), `sizelist.js`, `taglist.js`, plus store lists via merchant pages `ListStore.js` / `storeProduct.js`.

**Super admin lists:** `MerchantList.js`, `AdminList.js`, `AllAdminActivity.js`, `MerchantActivity.js`, `eachMerchantTracker.js`, `packageList.js`, `NotApprovedProducts.js`, `Order.js`, `CustomerList.js`, `UserList.js`, `verify_doc.js`, activity logs, etc.

### B. Create / edit form pages
Structure:
1. Sticky or top page header with Cancel (ghost) + Save (primary green)
2. Single white panel or stepped sections (react-form-stepper / Formik+Yup already used — restyle steppers green)
3. Consistent field spacing, Ant Form labels, focus ring green
4. Upload / dropzone (`react-dropzone`): dashed green border, green hover
5. Rich text (`react-quill-new`): toolbar themed green
6. Validation: toast + field errors — no blue Ant defaults

**Form pages:** `Addproduct.js`, `EditProducts.js`, `Addcat.js`, `AddSubCat.js`, `AddCoupon.js`, `Addblog.js`, `Addblogcat.js`, `AddblogSubcat.js`, `AddStore.js` (root + merchant), `Addbrand.js`, `Addcolor.js`, `AddSize.js`, `AddTag.js`, superAdmin `AddNewPackage.js`, `Register.js`, merchant `AddPromotion.js`, `VerifyDoc.js`, etc.

### C. Detail / view pages
Cards for metadata, status pills (`StatusPill.js`), secondary tables, back link. Cover: `ViewEnq.js`, `ViewOrder.js`, merchant `ProductDetail.js` / `oreder_Details.js`, superAdmin `OrderDetail.js`, `productDetail.js`, `ActivtyDetail.js`, `UserProfile.js`, `profile.js`, `eachMerchantStore.js`.

### D. Dashboards
Hero KPI row (`AnimatedStat` or Ant cards): soft green gradients, icons, sparklines if charts exist (Chart.js / `@ant-design/plots` / `react-chartjs-2`). Charts use green palette (#1B4332, #2D6A4F) + orange for secondary series only.

Cover: `Dashboard.js`, `superAdmin/superAdminDashboard.js`, `merchant/MerchantDashboard.js`, `Sales_Revenue_Reports.js`, `FinancialReport.js`.

### E. Auth & public gateways (admin-adjacent)
Premium centered card on soft green/cream background: `Login.js`, `ForgotPassword.js`, `ResetPassword.js`, `chnagePassword.js`, `verifyMessage.js`, `MerchantSignup.js`. Primary CTA green; links green; avoid orange-dominant auth.

### F. Chat
`NewChatList.js`, `NewChatRoom.js`, `CustomerProducts.js` (and legacy `ChatList.js` / `ChatRoom.js` if still reachable): replace orange-heavy gradients with green-primary chrome; orange only for unread badges. Thread list, bubble styles, composer, empty states — all under `.admin-shell` tokens.

---

## Page-by-page checklist (must touch)

### Public / auth
- [ ] `LandingPage.js` — only if shared CSS collision; prefer leave marketing copy, ensure admin CSS scoped
- [ ] `Login.js`
- [ ] `MerchantSignup.js`
- [ ] `superAdmin/ForgotPassword.js`, `ResetPassword.js`, `chnagePassword.js`, `verifyMessage.js`, `Register.js`

### Admin (`/admin` + MainLayout)
- [ ] `Dashboard.js`
- [ ] `Customers.js`
- [ ] Catalog: `Addproduct.js`, `Productlist.js`, `EditProducts.js`, merchant `ProductDetail.js` (used as view), `AddStore.js`/`ListStore.js`/`storeProduct.js`, `Addcat.js`/`Categorylist.js`, `AddSubCat.js`/`subCategorylist.js`
- [ ] Marketing: `AddCoupon.js`, `Couponlist.js`
- [ ] Ads: `Addblog.js`, `Bloglist.js`, `Addblogcat.js`, `Blogcatlist.js`, `AddblogSubcat.js`, `bSubcategoryList.js`
- [ ] FAQ: `Enquiries.js`, `ViewEnq.js`
- [ ] Chat: `Chat/NewChatList.js`, `NewChatRoom.js`, `CustomerProducts.js`
- [ ] `superAdmin/profile.js` (also routed under admin)

### Super Admin (`/superAdmin`)
- [ ] `superAdminDashboard.js`
- [ ] User mgmt: `Register.js`, `Customers.js` / `CustomerList.js` / `UserList.js`, `AdminList.js`, `adminActivityTrack.js`, `AllAdminActivity.js`, `ActivtyDetail.js`, `RolaActivity.js`
- [ ] Merchants: `MerchantList.js`, `MerchantActivity.js`, `eachMerchantTracker.js`, `eachMerchantStore.js`, `verify_doc.js`
- [ ] Packages: `AddNewPackage.js`, `packageList.js`
- [ ] Products: `NotApprovedProducts.js`, `productDetail.js`
- [ ] Orders/reports: `Order.js`, `OrderDetail.js`, `Sales_Revenue_Reports.js`
- [ ] Shared catalog/marketing/ads/FAQ/chat routes duplicated under `/superAdmin` — same components as admin; ensure they inherit shell styles (no per-role color forks)

### Merchant pages (`src/pages/merchant`) — restyle even if routing is partial
- [ ] `MerchantDashboard.js`, `AddStore.js`, `ListStore.js`, `storeProduct.js`, `ProductDetail.js`, `eachMerchantProductList.js`
- [ ] `new_order.js`, `FinishedOrder.js`, `oreder_Details.js`, `RejectedProduct.js`
- [ ] `AddPromotion.js`, `promotionlist.js`, `PackageSelect.js`
- [ ] `merchantPyment.js`, `FinancialReport.js`, `IssueList.js`, `ReportIssue.js`, `VerifyDoc.js`

### Orphan / utility pages still in tree — apply same patterns if linked
`Orders.js`, `ViewOrder.js`, `Brandlist.js`, `Addbrand.js`, `Colotlist.js`, `Addcolor.js`, `sizelist.js`, `AddSize.js`, `taglist.js`, `AddTag.js`, `test2.js` (skip or minimal if unused)

---

## Implementation rules

1. **Do not break auth/roles:** `PrivateRoutes` / `OpenRoutes` stay; only visual changes.
2. **Centralize:** expand `adminLayout.css` + `customTable.css`; optionally add `src/styles/tokens.css` and `adminForms.css`. Avoid scattering hex values in every page.
3. **Ant ConfigProvider** at app root (`App.js` or layouts) with Green Africa Farm theme.
4. **Responsive:** sidebar collapse + drawer already exist — polish breakpoints; tables scroll via `TableScrollWrapper`.
5. **Accessibility:** contrast on dark sidebar; focus rings; don't rely on color alone for status (keep `StatusPill` labels).
6. **Performance:** keep lazy routes in `App.js`; don't remove Suspense skeletons — restyle them.
7. **Copy/UI polish while restyling:** fix visible label inconsistencies (e.g. "subcategory List", trailing spaces in "User List ") only when touching those menu strings.
8. **Deliverables:** implement UI; summarize files changed; list any page you could not verify visually; screenshot key screens if tooling allows.

---

## Definition of done

- [ ] No default Ant blue primary in admin/superAdmin/merchant shells
- [ ] All three layouts share the same green system
- [ ] Every list page uses the shared table/filter/header pattern
- [ ] Every form page uses the shared form/header/actions pattern
- [ ] Dashboards feel premium with green KPI cards
- [ ] Chat is green-primary (orange accents only)
- [ ] Auth screens match brand
- [ ] `npm run build` succeeds
- [ ] Existing API calls and Redux flows still work

---

## One-liner for the agent

> Restyle the entire Green Africa Farm Vite/React Admin (`admin-react`) into a premium green-first design system using tokens `#09130e` / `#1B4332` / `#2D6A4F` with orange `#D97706` as accent only; update MainLayout, SuperAdminMainLayout, merchantMainLayout, shared components, `adminLayout.css`/`customTable.css`, and every page under `src/pages` (admin, superAdmin, merchant, Chat, auth) so dashboards, tables, forms, details, and chat all look cohesive and modern — without changing API or role routing behavior.
