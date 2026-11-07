# Green Africa Farm Admin — UI V2 Plan
**Palette lock: green · white · black · grey only (no orange)**

## Goals
- Full visual recreate of Landing, Login, Admin, Super Admin (and Merchant chrome)
- Light, modern, “big company” SaaS feel (Linear / Stripe / Vercel-adjacent)
- Consistent typography, spacing, color, and component patterns on every page
- Zero functional regressions; clean `npm run build`

## Color system (only these)
| Token | Hex | Use |
|-------|-----|-----|
| `--gaf-black` | `#0B0F0C` | Primary text, strong headings |
| `--gaf-ink` | `#111827` | Body text |
| `--gaf-green-950` | `#09130e` | Dark sidebar |
| `--gaf-green-900` | `#1B4332` | Primary actions, brand |
| `--gaf-green-700` | `#2D6A4F` | Hover, links, focus |
| `--gaf-green-100` | `#E8F5EF` | Soft fills, selected chips |
| `--gaf-green-50` | `#F3F7F4` | Page background tint |
| `--gaf-white` | `#FFFFFF` | Cards, surfaces |
| `--gaf-grey-500` | `#6B7280` | Muted / secondary text |
| `--gaf-grey-200` | `#E5E7EB` | Borders |
| `--gaf-grey-100` | `#F3F4F6` | Table headers, subtle panels |

**Banned:** `#D97706`, `#b45309`, `orange-*`, `amber-*` accents (replace with green or grey).

## Typography
- UI: **Inter** (already loaded) — body, labels, tables
- Display: **Fraunces** or keep serif for Landing H1 only
- Scale: 12 / 14 / 16 / 18 / 24 / 32 / 40 / 56 with tight tracking on headings
- Page title: 28–32px bold; section: 18–20px semibold; muted: 14px grey-500

## Spacing & layout rhythm
- Page padding: 24–32px
- Card gap: 16–24px
- Section vertical: 64–96px (landing), 24px (admin content)
- Radius: 12px controls, 16–20px cards, full pills for CTAs
- Shadows: soft black/green tint only (`rgba(11,15,12,0.06–0.12)`)

## Architecture of the redesign
1. **Design system foundation** — `tokens.css`, `gafAntdTheme.js`, `adminForms.css`, `adminLayout.css`, `customTable.css`; Ant `ConfigProvider` in `index.js`
2. **Chrome** — `MainLayout`, `SuperAdminMainLayout`, `merchantMainLayout`: light content, dark green sidebar OR light sidebar with green active states; white header; no orange badges (use green)
3. **Public** — Landing (hero blob kept) + Login: white/green/black only, image-forward landing, professional login card
4. **Shared components** — Skeletons, CustomModal, CustomInput, StatusPill, TableScrollWrapper, AnimatedStat
5. **Pages sweep** — all ~84 page files: strip orange/amber, unify headers/filters/tables/forms
6. **QA** — `npm run build`; spot-check `/`, `/login`, `/admin`, `/superAdmin`

## Page patterns (every screen)
- **List:** title row + primary green CTA · filter bar white card · table · green pagination
- **Form:** title · white panel · green Save · ghost Cancel
- **Dashboard:** KPI cards (white + light green tint) · charts in green greys · recent activity table
- **Chat:** green primary chrome (no orange unread — use green dot/badge)

## Execution order
Phase A → tokens/theme/CSS  
Phase B → layouts + shared components  
Phase C → Landing + Login  
Phase D → orange purge + page pattern CSS  
Phase E → build + visual polish  

## Success criteria
- [ ] No orange/amber brand accents remain in `src/`
- [ ] Landing, Login, Admin, Super Admin feel like one product
- [ ] Consistent fonts/spacing/colors
- [ ] `npm run build` exits 0
