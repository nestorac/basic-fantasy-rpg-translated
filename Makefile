# Makefile for generating PDF and web versions of the translated supplements
# Requires: pandoc and weasyprint

BUILD_DIR := build
WEB_DIR := $(BUILD_DIR)/web
PDF_DIR := $(BUILD_DIR)/pdf

# Find existing markdown sources (flat list)
EN_MDS := $(wildcard */*.en.md)
ES_MDS := $(wildcard */*.es.md)
ALL_MDS := $(EN_MDS) $(ES_MDS)

.PHONY: all pdf web clean dirs help index css resources

all: pdf web

dirs:
	mkdir -p $(PDF_DIR) $(WEB_DIR)

css: $(WEB_DIR)/style.css $(PDF_DIR)/print.css

# Copy images and other resources so relative paths work in HTML/PDF
resources: dirs
	@if [ -d thief-options-supplement/img ]; then \
		mkdir -p $(PDF_DIR)/img $(WEB_DIR)/img; \
		cp -a thief-options-supplement/img/. $(PDF_DIR)/img/; \
		cp -a thief-options-supplement/img/. $(WEB_DIR)/img/; \
	fi

$(WEB_DIR)/style.css:
	@echo 'body { font-family: system-ui, -apple-system, sans-serif; max-width: 800px; margin: 2rem auto; padding: 0 1rem; line-height: 1.6; color: #333; }' > $@
	@echo 'h1, h2, h3 { color: #1a1a1a; }' >> $@
	@echo 'table { border-collapse: collapse; width: 100%; margin: 1rem 0; }' >> $@
	@echo 'th, td { border: 1px solid #ddd; padding: 0.5rem; text-align: left; }' >> $@
	@echo 'th { background: #f5f5f5; }' >> $@
	@echo 'code { background: #f4f4f4; padding: 0.2rem 0.4rem; border-radius: 3px; }' >> $@
	@echo 'pre { background: #f4f4f4; padding: 1rem; overflow-x: auto; }' >> $@
	@echo 'a { color: #0066cc; }' >> $@

$(PDF_DIR)/print.css:
	@echo '@page { size: A4; margin: 1cm; }' > $@
	@echo 'body { font-family: "Liberation Serif", "DejaVu Serif", serif; font-size: 10pt; line-height: 1.35; color: #000; column-count: 2; column-gap: 0.8cm; }' >> $@
	@echo 'h1 { column-span: all; font-size: 18pt; margin-top: 0; }' >> $@
	@echo 'h2 { column-span: all; font-size: 14pt; margin-top: 1.2em; border-bottom: 1px solid #ccc; }' >> $@
	@echo 'h3 { font-size: 12pt; margin-top: 1em; }' >> $@
	@echo 'table { border-collapse: collapse; width: 100%; margin: 0.6em 0; font-size: 9pt; break-inside: avoid; }' >> $@
	@echo 'th, td { border: 1px solid #666; padding: 0.25em 0.4em; text-align: left; }' >> $@
	@echo 'th { background: #eee; }' >> $@
	@echo 'ul, ol { margin: 0.4em 0; padding-left: 1.2em; }' >> $@
	@echo 'p { margin: 0.4em 0; }' >> $@
	@echo 'nav, .toc { column-span: all; margin-bottom: 1em; }' >> $@

index: $(WEB_DIR)/index.html

$(WEB_DIR)/index.html: dirs css
	@echo '<!DOCTYPE html>' > $@
	@echo '<html lang="en"><head><meta charset="utf-8"><title>Basic Fantasy RPG Translated</title><link rel="stylesheet" href="style.css"></head><body>' >> $@
	@echo '<h1>Basic Fantasy RPG — Translated Supplements</h1>' >> $@
	@echo '<h2>Spellcaster Options / Opciones de Conjuradores</h2><ul>' >> $@
	@echo '<li><a href="spellcaster_options.en.html">English</a></li>' >> $@
	@echo '<li><a href="spellcaster_options.es.html">Castellano</a></li></ul>' >> $@
	@echo '<h2>Thief Options Supplement / Suplemento de Opciones del Ladrón</h2><ul>' >> $@
	@echo '<li><a href="thief-options-supplement.en.html">English</a></li>' >> $@
	@echo '<li>Castellano (pending translation)</li></ul>' >> $@
	@echo '<p><small>Generated from Markdown sources. License: CC BY-SA.</small></p></body></html>' >> $@

PANDOC_WEB_OPTS := --standalone --toc --toc-depth=2 --css=style.css --resource-path=.:thief-options-supplement:spellcaster
PANDOC_PDF_HTML_OPTS := --standalone --toc --toc-depth=2 --css=print.css --resource-path=.:thief-options-supplement:spellcaster

# Explicit rules for known files (more reliable)
$(WEB_DIR)/spellcaster_options.en.html: spellcaster/spellcaster_options.en.md $(WEB_DIR)/style.css | dirs resources
	pandoc $< -o $@ $(PANDOC_WEB_OPTS) --metadata title="Spellcaster Options" --metadata lang=en

$(WEB_DIR)/spellcaster_options.es.html: spellcaster/spellcaster_options.es.md $(WEB_DIR)/style.css | dirs resources
	pandoc $< -o $@ $(PANDOC_WEB_OPTS) --metadata title="Opciones de Conjuradores" --metadata lang=es

$(WEB_DIR)/thief-options-supplement.en.html: thief-options-supplement/thief-options-supplement.en.md $(WEB_DIR)/style.css | dirs resources
	pandoc $< -o $@ $(PANDOC_WEB_OPTS) --metadata title="Thief Options" --metadata lang=en

# Spanish thief when it exists
ifneq ($(wildcard thief-options-supplement/thief-options-supplement.es.md),)
$(WEB_DIR)/thief-options-supplement.es.html: thief-options-supplement/thief-options-supplement.es.md $(WEB_DIR)/style.css | dirs resources
	pandoc $< -o $@ $(PANDOC_WEB_OPTS) --metadata title="Opciones del Ladrón" --metadata lang=es
WEB_THIEF_ES := $(WEB_DIR)/thief-options-supplement.es.html
else
WEB_THIEF_ES :=
endif

$(PDF_DIR)/spellcaster_options.en.html: spellcaster/spellcaster_options.en.md $(PDF_DIR)/print.css | dirs resources
	pandoc $< -o $@ $(PANDOC_PDF_HTML_OPTS) --metadata title="Spellcaster Options" --metadata lang=en

$(PDF_DIR)/spellcaster_options.es.html: spellcaster/spellcaster_options.es.md $(PDF_DIR)/print.css | dirs resources
	pandoc $< -o $@ $(PANDOC_PDF_HTML_OPTS) --metadata title="Opciones de Conjuradores" --metadata lang=es

$(PDF_DIR)/thief-options-supplement.en.html: thief-options-supplement/thief-options-supplement.en.md $(PDF_DIR)/print.css | dirs resources
	pandoc $< -o $@ $(PANDOC_PDF_HTML_OPTS) --metadata title="Thief Options" --metadata lang=en

ifneq ($(wildcard thief-options-supplement/thief-options-supplement.es.md),)
$(PDF_DIR)/thief-options-supplement.es.html: thief-options-supplement/thief-options-supplement.es.md $(PDF_DIR)/print.css | dirs resources
	pandoc $< -o $@ $(PANDOC_PDF_HTML_OPTS) --metadata title="Opciones del Ladrón" --metadata lang=es
PDF_THIEF_ES_HTML := $(PDF_DIR)/thief-options-supplement.es.html
else
PDF_THIEF_ES_HTML :=
endif

$(PDF_DIR)/%.pdf: $(PDF_DIR)/%.html
	weasyprint $< $@

web: dirs css index resources $(WEB_DIR)/spellcaster_options.en.html $(WEB_DIR)/spellcaster_options.es.html $(WEB_DIR)/thief-options-supplement.en.html $(WEB_THIEF_ES)

pdf: dirs resources $(PDF_DIR)/spellcaster_options.en.pdf $(PDF_DIR)/spellcaster_options.es.pdf $(PDF_DIR)/thief-options-supplement.en.pdf $(patsubst %.html,%.pdf,$(PDF_THIEF_ES_HTML))

clean:
	rm -rf $(BUILD_DIR)

help:
	@echo "Targets: all, pdf, web, clean, help"
	@echo "Builds available English and Spanish versions."
	@echo "Copies image resources so relative paths work in PDF and web."
