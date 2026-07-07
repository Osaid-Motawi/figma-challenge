# Figma Landing Page — Hero Section

A responsive, mobile-first recreation of the *"A Collection of Figma Landing Page — Hero Section Templates"* design, built with semantic **HTML5** and **CSS3** (no frameworks).

## ✨ Features

- **Semantic HTML5** — `<main>`, `<figure>`/`<figcaption>` for the author card, meaningful headings and alt text.
- **Mobile-first & fully responsive** — single-column on phones, two-column layout from `992px` up. Tested from ~320px to large desktops.
- **Reusable CSS classes** — a `.container` layout helper, BEM-style component classes (`.hero`, `.author`, …), and CSS custom properties (design tokens) for colors, spacing, and typography.
- **Matches the design** — Poppins typography, the exact lavender author pill (`#EBE7F6`), purple accent (`#6C4FD8`), fluid heading sizes, and spacing sampled from the source.
- **Accessible** — decorative images hidden from assistive tech, descriptive alt text, `prefers-reduced-motion` support.
- **No Bootstrap / Tailwind** — hand-written CSS only.

## 📁 Folder structure

```
/
├── index.html
├── css/
│   └── style.css
├── images/
│   ├── templates-collage.png   # right-side template showcase
│   ├── avatar.png              # author avatar
│   └── blob-green.png          # decorative accent
└── README.md
```

## 🚀 Usage

No build step required. Open `index.html` directly in a browser, or serve the folder:

```bash
# Python
python -m http.server 8000

# Node
npx serve
```

Then visit `http://localhost:8000`.

## 🎨 Design tokens

| Token            | Value      | Use                    |
| ---------------- | ---------- | ---------------------- |
| `--color-heading`| `#0A0A0A`  | Main heading           |
| `--color-body`   | `#333333`  | Subtitle / body text   |
| `--color-purple` | `#6C4FD8`  | Author name accent     |
| `--color-pill`   | `#EBE7F6`  | Author card background |
| `--color-role`   | `#6E6E80`  | "UI/UX Designer" label |
| `--font-base`    | Poppins    | All type               |

## 📝 Notes

The right-side collage of template previews is a single showcase image cropped from
the original Figma design (the individual template mockups are not distributable as
separate assets). Everything else — layout, typography, the author card, and the
decorative blob placement — is reconstructed in HTML/CSS.

## 👤 Design credit

Original design: **Nagarjuna Pulugam** — UI/UX Designer.
