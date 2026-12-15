# Customizable Geocache Container

👉 **[Customize in WebSCAD](https://rocka84.github.io/webscad/?gh=Rocka84/geocache_container_scad&ref=main&file=cache_container.scad&mode=customizer)**

A parametric, PETling-compatible geocache container and lid written in OpenSCAD.

## Features

- **PETling-compatible or custom diameter:** Supports **PCO 1881** (modern short 28 mm PETling, 2.7 mm pitch), **PCO 1810** (classic tall 28 mm PETling, 3.175 mm pitch), or **`custom`** for any `inner_diameter` (10–120 mm, with thread pitch, depth, clearance, and wall thickness automatically scaling up for larger diameters).
- **Custom text:** Up to two lines on front and back with automatic per-line font sizing (or manual override) and selectable vertical or horizontal (wrapped) orientation per side.
- **Optional Geocaching logo:** Place on front and/or sides with adjustable size and orientation.
- **Multicolor & multi-material ready:** Export `container` + `text_only` for flush multicolor prints, and `lid` + `gasket` for a flat TPU sealing gasket.
- **Flat TPU gasket (`gasket`):** Sits captive in a dedicated recess at the lid floor (held in place by the lid thread, also seals on real PETlings). Print separately in TPU or load together with `lid` for multi-material printing.
- **Customizable dimensions & lid options:** Set the usable interior height including neck/thread (`inner_height`, with total dimensions logged to the console), flush-with-lid body or custom `wall_thickness`, lid eyelets, and an optional pole cap.

## Local Usage (OpenSCAD)

1. Open `cache_container.scad` in a recent OpenSCAD version (recommended: OpenSCAD snapshot with Manifold enabled; optionally enable `textmetrics` under *Preferences → Features* for exact font metrics).
2. If you want to use the optional Geocaching logo locally, place a `geocaching.svg` file in the same directory as `cache_container.scad`. *(In WebSCAD, the SVG is loaded automatically.)*

## License & Third-Party Assets

- **OpenSCAD model & presets (`cache_container.scad`, `cache_container.json`):** Licensed under [Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0)](LICENSE).
- **Fonts (`fonts/`):** The bundled *TeX Gyre Heros* / *TeX Gyre Heros Condensed* fonts are licensed separately under the **GUST Font License (GFL)** — see [`fonts/GUST-FONT-LICENSE.txt`](fonts/GUST-FONT-LICENSE.txt) and [`fonts/README-TeX-Gyre-Heros.txt`](fonts/README-TeX-Gyre-Heros.txt).
- **Geocaching logo:** Not included in this repository. The Geocaching logo is a registered trademark of Groundspeak, Inc.
