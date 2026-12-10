# Walls

An [Omarchy](https://omarchy.org) shell plugin for browsing high-resolution wallpapers from the bar. Click the 󰸉 icon, pick a source and a collection, choose an image in Omarchy's image picker, and it becomes your background.

## Install

```bash
omarchy plugin add https://github.com/mehmed-faheim-arslan/omarchy-walls --enable
```

## Sources

| Tab | Source | What you get |
| --- | --- | --- |
| Stålenhag | [simonstalenhag.se](https://www.simonstalenhag.se) | His seven series, in 4K/2560px where available |
| GitHub | 14 curated wallpaper repos (dharmx/walls, rose-pine, nordic, gruvbox, catppuccin, dracula…) | One collection per folder |
| Wallhaven | [wallhaven.cc](https://wallhaven.cc) API | Top wallpapers of the year, safe for work, at least 2560×1440 |
| Commons | [Wikimedia Commons](https://commons.wikimedia.org) featured pictures | Freely licensed photos, landscape-shaped, at least 2560px wide |
| NASA | [NASA Image and Video Library](https://images.nasa.gov) | Public domain originals, landscape-shaped, at least 1920px wide |
| Bing | Bing image of the day | The last 8 days, in 4K |
| ESA | [ESA/Hubble](https://esahubble.org) and [ESA/Webb](https://esawebb.org) | Top 100 images each, at 4000px |

No API keys are needed. The GitHub, Commons, NASA, Bing and ESA lists are all edited at the top of each source's section in `walls`.

## How it works

- `walls` is a Bash helper. `walls collections` lists every collection as JSON for the popup; `walls open <source>/<collection>` downloads previews, opens `omarchy-menu-images`, downloads the full image you pick and sets it with `omarchy-theme-bg-set`.
- Collection lists and previews are cached in `~/.cache/omarchy/mehmed.walls/` and refreshed once a day.
- Wallpapers you pick are saved in `~/Pictures/Wallpapers/<source>/<collection>/` and reused next time.
- GitHub previews are resized by [wsrv.nl](https://wsrv.nl) so the picker doesn't download full-size originals just to show thumbnails.

Requires `curl`, `jq` and `flock`, all present on Omarchy.

## Licensing of the images

This plugin only links to images; it doesn't distribute any. Each image keeps its own license:

- **Simon Stålenhag** and **Bing** images are copyrighted. Use them as personal wallpapers only.
- **Wallhaven** and the **GitHub repos** collect images from many artists under varying terms.
- **Wikimedia Commons** featured pictures are freely licensed (usually Creative Commons; check each file's page for attribution terms).
- **NASA** images are generally public domain.
- **ESA/Hubble and ESA/Webb** images are CC BY 4.0, credit ESA.

## License

The plugin's code is [MIT](LICENSE). The license covers this repository only, not the wallpapers it downloads.
