# Presio for LaTeX

Speaker notes and embedded media for PDF slide decks presented with
[Presio](https://presio.xyz) — the LaTeX counterpart to the
[Presio Typst package](https://github.com/benedict-armstrong/presio-typst-package).

Write your notes next to the slide they belong to, drop a video into a frame,
compile, and upload the PDF. Presio picks both up automatically.

[![Open in Overleaf](https://img.shields.io/badge/Open%20in%20Overleaf-1F2A37?logo=overleaf&logoColor=white)](https://www.overleaf.com/docs?snip_uri[]=https://raw.githubusercontent.com/benedict-armstrong/presio-latex-package/main/starter/main.tex&snip_uri[]=https://raw.githubusercontent.com/benedict-armstrong/presio-latex-package/main/presio.sty&snip_uri[]=https://raw.githubusercontent.com/benedict-armstrong/presio-latex-package/main/starter/clip.gif&snip_uri[]=https://raw.githubusercontent.com/benedict-armstrong/presio-latex-package/main/starter/poster.png&snip_name[]=main.tex&snip_name[]=presio.sty&snip_name[]=clip.gif&snip_name[]=poster.png&engine=pdflatex)
[![Present on Presio](https://img.shields.io/badge/Present%20on%20Presio-7C3AED)](https://presio.xyz/present?from=https://github.com/benedict-armstrong/presio-latex-package/blob/main/starter/main.pdf)
[![Preview in VS Code](https://img.shields.io/badge/Preview%20in%20VS%20Code-007ACC?logo=visualstudiocode&logoColor=white)](https://marketplace.visualstudio.com/items?itemName=presio.presio-preview)

> [!Note]
>  If you prefer **typst** check out the [presio typst counterpart](https://github.com/benedict-armstrong/presio-typst-package)


```latex
\documentclass{beamer}
\usepackage{presio}

\begin{document}

\begin{frame}{Introduction}
  Hello world.
  \presionote{Remember to mention the demo before moving on.}
\end{frame}

\begin{frame}{The demo}
  \presiomedia[width=0.7\linewidth]{https://www.youtube.com/watch?v=dQw4w9WgXcQ}
\end{frame}

\end{document}
```

Framework-agnostic: it works with beamer, powerdot, or a plain document with one
page per slide.

## Requirements

- **pdfLaTeX or LuaLaTeX.** XeLaTeX cannot embed files into the PDF (the
  `embedfile` backend needs pdfTeX or LuaTeX in PDF mode), and the package stops
  with an error there.
- **Two compilation passes.** Page numbers and media positions travel through
  the `.aux` file. `latexmk` and Overleaf do this automatically; a single bare
  `pdflatex` run will warn that the sidecars are incomplete.

## Install

### Overleaf, or any project you want self-contained

Copy `presio.sty` next to your `.tex` file. That's the whole install — no
package manager involved, and it works on every TeX Live version Overleaf
offers. The [`starter/`](starter/) directory is a ready-made deck that
exercises every feature of the package — run `make starter` to populate it, or
click **Open in Overleaf** at the top of this README to seed a project from it.

### Preview in VS Code

The [Presio Preview](https://marketplace.visualstudio.com/items?itemName=presio.presio-preview) extension shows a compiled deck next to its source,
drawn by Presio's own renderer: videos and GIFs play on their slides, with the
speaker notes alongside. It reloads whenever the PDF is rebuilt, so pair it
with `latexmk -pvc` (or LaTeX Workshop's build on save).

### TeX Live / MiKTeX

Not on CTAN yet. Until it is, use the copy-the-`.sty` route above.

## Speaker notes

### `\presionote{...}`

```latex
\presionote{Remember to mention the demo.

Blank lines become markdown paragraphs, and characters like \_ \& \% \# survive.}
```

The argument is captured as text rather than typeset, so LaTeX specials come
through literally. Common escapes (`\_`, `\&`, `\%`, `\#`, `\$`, `\{`, `\}`) are
unescaped for you, since markdown would otherwise render the backslashes.

Two limits: braces inside the argument must balance, and single newlines
collapse into spaces. For anything structured, use the environment.

### `presionotes`

```latex
\begin{frame}[fragile]{Results}
  ...
  \begin{presionotes}
Cover these in order:

- the problem
- the approach
- the numbers

**Stop** at ten minutes.
  \end{presionotes}
\end{frame}
```

Captured verbatim, so markdown lists, code fences and hard line breaks survive.
Leading and trailing blank lines are trimmed.

Two things to know: inside beamer the frame must be marked `[fragile]`, and
lines are recorded with their indentation intact — so don't indent the body, or
markdown will read it as a code block.

Multiple notes on the same slide are concatenated in source order, separated by
a blank line. Under beamer, a note inside a frame with overlays is recorded once
per overlay, so every resulting PDF page gets its own copy.

## Media

```latex
\presiomedia[width=0.7\linewidth]{https://www.youtube.com/watch?v=dQw4w9WgXcQ}
\presiomedia[width=8cm, autoplay, loop]{clips/demo.mp4}
\presiomedia[width=8cm, autoplay, keyframes={2, 4.5}]{clips/steps.mp4}
\presiomedia[width=0.5\linewidth, poster=frames/first.png]{clips/demo.gif}
```

| Option         | Default             | Meaning                                              |
| -------------- | ------------------- | ---------------------------------------------------- |
| `width`        | `0.6\linewidth`     | Width of the media box                               |
| `height`       | from `aspect-ratio` | Height of the media box                              |
| `aspect-ratio` | `16/9`              | Used when `height` is not given                      |
| `poster`       | none                | Image drawn in the printed PDF in place of the video |
| `autoplay`     | `false`             | Start playing when the slide appears                 |
| `loop`         | `false`             | Repeat when finished                                 |
| `keyframes`    | none                | Videos: seconds at which next / previous stop, like builds (below) |

Sources are classified automatically:

- `youtube.com/watch?v=…` and `youtu.be/…` → a YouTube embed
- `vimeo.com/…` → a Vimeo embed
- any other `https://` URL → a direct video URL
- anything else → a local file, whose bytes are embedded in the PDF, so the deck
  still plays with no network

Local files must be `.gif`, `.mp4` or `.webm`. A missing file is reported as a
warning and skipped rather than failing the build.

`keyframes` turn a video into steps. While presenting, next plays on to the next
keyframe and stops there (pressed while it plays, it skips straight there);
after the last, it plays the rest, and the next press goes to the next slide.
Previous goes back to the keyframe before. They apply to video files and video
URLs, not GIFs or YouTube / Vimeo.

Where the placeholder box lands on the page is where Presio puts the player, so
position it as you would any other figure.

## How it works

Presio reads JSON sidecars from the PDF's embedded files. This package writes
the same ones the Typst package does:

```
notes-slide-<N>.json        {"slide": N, "notes": "<markdown>"}
media-slide-<N>-<id>.json   {slide, id, kind, mime, x_pt, y_pt, w_pt, h_pt, …}
media-m<id>.<ext>           raw bytes for local media
```

Those files are written next to your `.tex` during the build and can be deleted
freely afterwards — they live inside the PDF once it is compiled.

You can check a compiled deck at [presio.xyz/check](https://presio.xyz/check),
which lists every sidecar it finds and flags malformed ones.

## Status

v0.2.0 — working, and verified against Presio's own PDF reader, but young. Known
gaps:

- no XeLaTeX support (see Requirements)
- notes and media positions rely on `zref`, so anything that moves content after
  the fact (some `\only`/overlay tricks) may need a third pass
- beamer's own `\note{...}` is not yet wired up to feed Presio
- not on CTAN yet

## Licence

LPPL 1.3c. See [LICENSE](LICENSE).
