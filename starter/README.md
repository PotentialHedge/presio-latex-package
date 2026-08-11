# Presio starter deck

A beamer deck wired up for [Presio](https://presio.xyz) that also exercises every
feature of the package — speaker notes, the `presionotes` environment, and every
kind of `\presiomedia` source (YouTube, Vimeo, direct URL, local file).

Everything needed is in this directory — `presio.sty` is copied next to
`main.tex` by `make` (or bundled in the Overleaf zip), so there is nothing to
install. `clip.gif` and `poster.png` are the local media used by the demo frames;
replace them with your own when you adapt the deck.

## Use it on Overleaf

Use the **Open in Overleaf** button at the top of the [package README](../README.md),
or upload this directory as a project (or zip it and use Overleaf's *New Project →
Upload Project*). Compile with **pdfLaTeX** or **LuaLaTeX** — XeLaTeX cannot
embed the files Presio reads.

## Use it locally

From the repository root:

```sh
make starter
```

This copies the package into `starter/` and runs `latexmk`. Then upload
`starter/main.pdf` to [presio.xyz](https://presio.xyz). Your speaker notes and
media travel inside the PDF.

Two passes are required, which `latexmk` handles for you.

See the [package README](../README.md) for the full `\presionote` and
`\presiomedia` reference.
