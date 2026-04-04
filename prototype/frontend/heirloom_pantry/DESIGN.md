```markdown
# Design System: The Heirloom Archive

## 1. Overview & Creative North Star
**The Creative North Star: "The Digital Curator"**

This design system rejects the sterile, "plastic" nature of modern SaaS interfaces in favor of the tactile warmth of a family estate. We are building a "Digital Curator"—an experience that feels less like a database and more like a leather-bound ledger or a perfectly organized vintage pantry. 

To achieve this, the design breaks the "template" look through **intentional asymmetry** and **tonal depth**. We favor organic layouts where elements breathe, using generous whitespace to suggest the luxury of time and care. Elements should overlap slightly (e.g., an image chip breaking the boundary of a container) to mimic the way physical objects are layered on a tabletop.

---

## 2. Colors & Atmospheric Depth

The palette is rooted in organic, culinary, and archival tones. We avoid pure blacks and optical whites, opting instead for a spectrum of creams and roasted browns.

### The "No-Line" Rule
**Explicit Instruction:** Designers are prohibited from using 1px solid borders to section content. Boundaries must be defined solely through background color shifts. A `surface-container-low` card sitting on a `surface` background provides all the separation necessary. If you feel the need for a line, use more whitespace instead.

### Surface Hierarchy & Nesting
Treat the UI as stacked sheets of fine parchment. 
- **Base Layer:** `surface` (#fcf9f0) – The desk or table.
- **Structural Sections:** `surface-container-low` (#f6f3ea) – Large organizational blocks.
- **Interactive Elements:** `surface-container-highest` (#e5e2da) – Active cards or utility bars.

### The "Glass & Gradient" Rule
To add "soul," use subtle linear gradients on primary actions (transitioning from `primary` #442a22 to `primary-container` #5d4037). For floating navigation or modals, utilize **Glassmorphism**: use a semi-transparent `surface-container` with a `backdrop-filter: blur(12px)`. This allows the "pantry" colors to bleed through, creating a soft, integrated feel.

---

## 3. Typography: The Editorial Voice

We pair the literary elegance of **Newsreader** (Serif) with the functional clarity of **Plus Jakarta Sans** (Sans-Serif).

*   **Display & Headlines (Newsreader):** Used for titles, item names, and section headers. The variable optical sizing of Newsreader provides a custom, bespoke feel that evokes 19th-century bookbinding.
*   **Body & Labels (Plus Jakarta Sans):** Used for metadata, descriptions, and functional UI. It provides a clean, modern contrast that ensures the app remains highly usable and accessible.

**Hierarchy Goal:** A `display-md` headline should feel like a title page, while `label-sm` metadata should feel like a hand-stamped serial number.

---

## 4. Elevation & Depth

We eschew "Material" shadows for **Tonal Layering**.

*   **The Layering Principle:** Place a `surface-container-lowest` card on a `surface-container-low` section to create a soft, natural lift. This mimics the subtle shadows of paper on paper.
*   **Ambient Shadows:** For "floating" elements (e.g., a FAB or a detached menu), use a shadow with a `24px` blur and `4%` opacity, tinted with `on-surface` (#1c1c17). Never use pure black shadows.
*   **The Ghost Border Fallback:** If a boundary is strictly required for accessibility, use `outline-variant` (#d4c3be) at **15% opacity**. It should be felt, not seen.

---

## 5. Components & Primitive Styling

### Buttons
*   **Primary:** Solid `primary` (#442a22) with `on-primary` text. Use `xl` (1.5rem) roundedness.
*   **Secondary:** `secondary-container` (#d4e7ac) with `on-secondary-container` (#586839). This represents the "Safe/In-Stock" state.
*   **Tertiary:** No container, just `primary` text with a subtle underline on hover.

### Cards & Lists
*   **The Divider Ban:** Do not use horizontal rules. Separate list items using `8px` of vertical spacing and a very subtle background shift on hover (`surface-container-high`).
*   **Inventory Cards:** Use `lg` (1rem) corner radius. Elements inside the card (like quantity badges) should use the `tertiary` (#591d08) "Terracotta" color for visibility against the cream background.

### Input Fields
*   **Styling:** Inputs should not be boxes, but "fields" defined by a `surface-container-highest` background and a `bottom-border` only (using the Ghost Border rule).
*   **Focus State:** The bottom border transforms into a `2px` `primary` line.

### Chips (The "Pantry Tags")
*   Use `secondary-fixed` for category tags (e.g., "Dairy," "Spices").
*   Shape: `full` (pill-shaped) to contrast against the more architectural card shapes.

### Contextual Components
*   **The "Stock Dial":** A custom gauge using `secondary` (Sage) to show fullness and `tertiary` (Terracotta) when an item is running low.
*   **The "Parchment Modal":** Full-screen overlays should use a subtle grain texture overlay at 3% opacity to mimic the feel of an old recipe card.

---

## 6. Do’s and Don’ts

### Do:
*   **Embrace Asymmetry:** Align some text left and some metadata right to create a "scrapbook" feel.
*   **Use Texture:** Apply a global noise filter (opacity 0.02) to the `background` to eliminate the "digital flat" look.
*   **Prioritize Softness:** Use the `xl` (1.5rem) roundedness for large containers and `md` (0.75rem) for smaller buttons.

### Don't:
*   **Don't use high-contrast borders:** They break the "pantry" immersion and make the app feel like a spreadsheet.
*   **Don't use "Pure" colors:** Avoid #000000 or #FFFFFF. Stick strictly to the Parchment (#fcf9f0) and Chocolate (#442a22) tokens.
*   **Don't overcrowd:** If a screen feels busy, increase the spacing scale rather than adding dividers or boxes.

---

## 7. Motion & Interaction
Interactions should be "weighted." 
*   **Transitions:** Use `cubic-bezier(0.4, 0, 0.2, 1)` for all transitions. 
*   **Hover States:** Elements shouldn't just change color; they should subtly lift (a slight y-axis shift of -2px) as if being picked up from a shelf.```