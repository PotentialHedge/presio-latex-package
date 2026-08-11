LATEXMK ?= latexmk -pdf -interaction=nonstopmode

.PHONY: all example starter zip clean

all: example starter

# starter/ ships a copy of the package so the directory is self-contained and
# can be uploaded to Overleaf as-is. Keep it in step with the source.
starter/presio.sty: presio.sty
	cp $< $@

example: starter/presio.sty
	cd example && TEXINPUTS=..: $(LATEXMK) demo.tex

starter: starter/presio.sty
	cd starter && $(LATEXMK) main.tex

# The archive an "Open in Overleaf" button points at:
#   https://www.overleaf.com/docs?snip_uri=<url of presio-starter.zip>
zip: starter/presio.sty
	rm -f presio-starter.zip
	cd starter && zip -q -r ../presio-starter.zip main.tex presio.sty README.md

clean:
	cd example && latexmk -C >/dev/null 2>&1 || true
	cd starter && latexmk -C >/dev/null 2>&1 || true
	rm -f example/*-slide-*.json starter/*-slide-*.json presio-starter.zip
