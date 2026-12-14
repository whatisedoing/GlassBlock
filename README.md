# Glass Block Map

A shared web app for tagging glass block sightings around the neighbourhood and seeing them on a map.

## What it does
- One-tap tagging (Simple) or tagging with type, colour, building, photo and notes (Detailed)
- Map with pins coloured by who tagged them; pins can be moved
- List view, scoreboard and profiles

## Files
| File | What it is |
|---|---|
| `index.html` | The whole app: styles, screens and logic |
| `manifest.webmanifest` | Name and icons for "Add to Home screen" |
| `icon-192.png`, `icon-512.png` | App icons |

## Finding your way around `index.html`
Search for these comment headings: `sign-in`, `navigation & data`, `profiles`, `scoreboard`, `list`, `tagging`, `simple mode`, `editing`, `map`, `profile editor`.

## Backend and services
- Database setup is saved in [`supabase/`](supabase/)
- Supabase project: **My Apps** (`wupafyrlpzxbvhpvpfvg`), shared with the other personal apps
- Tables: `glass_blocks`, `glass_profiles`; storage bucket: `glassblock-photos`
- Maps: Leaflet with OpenStreetMap
- The project URL and publishable key are near the top of the script in `index.html`

## Updating
Upload the changed files to `main`; GitHub Pages republishes on its own. Bump the version on the home screen (search `id="ver"`) with each new build.
