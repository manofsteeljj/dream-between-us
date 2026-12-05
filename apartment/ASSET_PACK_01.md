# Dreams Between Us — Apartment Asset Pack 01

This first apartment dressing pass is generated from native Godot 4 meshes and materials. It requires no external models, textures, or plugins.

## Included props

- Bed frame, mattress, pillows, folded blanket, headboard, and rug
- Nightstand with lamp details
- Study desk with monitor, screen, keyboard, notebook, and drawer
- Desk chair
- Wardrobe with doors and handles
- Bookshelf with books
- Framed keepsake photograph
- Small potted plant
- Warm bedside and desk lighting
- Muted room materials and a filmic ambient environment

## Integration

The apartment scene attaches apartment_dressing.gd to the apartment root. The script creates the dressing at runtime using BoxMesh, CylinderMesh, StandardMaterial3D, and OmniLight3D.

The assets are currently visual dressing only; they do not yet have individual collision bodies or interaction logic. The keepsake frame is a placeholder visual prop, not the final story photograph.

## Placement

The bedroom and study props are arranged around the existing player spawn while leaving a route toward the Dreamdoor. Adjust the positions in apartment_dressing.gd as the apartment layout evolves.
