# Architectural Clay starter assets

Six original generated generic equipment renders. Tile order from the 1536 × 1024 source contact sheet: lat, bench, legpress, row, curl, press. Each asset is 504 × 504, cropped to exclude divider pixels. The generation-only chromakey material is vivid magenta on upholstery. Extraction neutralizes pink in the base and creates an aligned grayscale alpha mask (padding only). Flutter uses BlendMode.modulate on the mask over the base; the source photos are not edited. Dumbbells have no padding region.

For new assets, retain identical camera, soft light, neutral frame and functional silhouette as specified in docs/exercises.md. Asset pipeline utility: from root, node app/tool/build_clay_assets.mjs path/to/contact-sheet.png. The utility expects 8-bit RGB, non-interlaced PNG; current layout assumes 3×2 with square tiles and names of the initial six exercises. Review every base/mask before replacing. The starter render is a generic visual aid, not a reconstruction of a user's gym device. No logos. The physical geometry and all theme appearances have not yet been clinically/visually validated.

Asset rights and provenance review: see [NOTICE.md](../../../NOTICE.md). This project-generated raster artwork is separate from the blanket AGPL code license.
