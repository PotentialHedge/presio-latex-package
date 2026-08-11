# Presio starter deck

A minimal deck wired up for [Presio](https://presio.xyz). Everything needed is
in this directory — `presio.sty` sits next to `main.tex`, so there is nothing to
install.

## Use it on Overleaf

Upload this directory as a project (or zip it and use Overleaf's *New Project →
Upload Project*). Compile with **pdfLaTeX** or **LuaLaTeX** — XeLaTeX cannot
embed the files Presio reads.

## Use it locally

```sh
latexmk -pdf main.tex
```

Then upload `main.pdf` to [presio.xyz](https://presio.xyz). Your speaker notes
and media travel inside the PDF.

Two passes are required, which `latexmk` handles for you.

See the [package README](../README.md) for the full `\presionote` and
`\presiomedia` reference.
