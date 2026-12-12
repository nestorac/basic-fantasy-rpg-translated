# Makefile for generating PDF and web versions of the translated supplements
# Requires: pandoc and weasyprint
# Install:
#   sudo apt install pandoc
#   pip install weasyprint
#   (or: sudo apt install weasyprint)

# Directories
SRC_DIR := spellcaster
BUILD_DIR := build
WEB_DIR := $(BUILD_DIR)/web
PDF_DIR := $(BUILD_DIR)/pdf

# Source files
EN_MD := $(SRC_DIR)/spellcaster_options.en.md
ES_MD := $(SRC_DIR)/spellcaster_options.es.md

# Output files
EN_PDF := $(PDF_DIR)/spellcaster_options.en.pdf
ES_PDF := $(PDF_DIR)/spellcaster_options.es.pdf
EN_HTML := $(WEB_DIR)/spellcaster_options.en.html
ES_HTML := $(WEB_DIR)/spellcaster_options.es.html
EN_PDF_HTML := $(PDF_DIR)/spellcaster_options.en.html
ES_PDF_HTML := $(PDF_DIR)/spellcaster_options.es.html

# Pandoc options for web HTML
PANDOC_WEB_OPTS := --standalone \
	--toc \
	--toc-depth=2 \
	--css=style.css

# Pandoc options for PDF intermediate HTML (only print.css)
PANDOC_PDF_HTML_OPTS := --standalone \
	--toc \
	--toc-depth=2 \
	--css=print.css

.PHONY: all pdf web clean dirs help

all: pdf web

pdf: dirs $(EN_PDF) $(ES_PDF)

web: dirs $(EN_HTML) $(ES_HTML) $(WEB_DIR)/style.css $(WEB_DIR)/index.html

dirs:
	mkdir -p $(PDF_DIR) $(WEB_DIR)

# Intermediate HTML for PDF (only print.css)
$(EN_PDF_HTML): $(EN_MD) $(PDF_DIR)/print.css
	pandoc $< -o $@ $(PANDOC_PDF_HTML_OPTS) --metadata title="Spellcaster Options" --metadata lang=en

$(ES_PDF_HTML): $(ES_MD) $(PDF_DIR)/print.css
	pandoc $< -o $@ $(PANDOC_PDF_HTML_OPTS) --metadata title="Opciones de Conjuradores" --metadata lang=es

# PDF via WeasyPrint (A4, 1cm margins, two columns)
$(EN_PDF): $(EN_PDF_HTML)
	weasyprint $< $@

$(ES_PDF): $(ES_PDF_HTML)
	weasyprint $< $@

# Web HTML targets
$(EN_HTML): $(EN_MD) $(WEB_DIR)/style.css
	pandoc $< -o $@ $(PANDOC_WEB_OPTS) --metadata title="Spellcaster Options" --metadata lang=en

$(ES_HTML): $(ES_MD) $(WEB_DIR)/style.css
	pandoc $< -o $@ $(PANDOC_WEB_OPTS) --metadata title="Opciones de Conjuradores" --metadata lang=es

# CSS for web version
$(WEB_DIR)/style.css:
	@echo 'body { font-family: system-ui, -apple-system, sans-serif; max-width: 800px; margin: 2rem auto; padding: 0 1rem; line-height: 1.6; color: #333; }' > $@
	@echo 'h1, h2, h3 { color: #1a1a1a; }' >> $@
	@echo 'table { border-collapse: collapse; width: 100%; margin: 1rem 0; }' >> $@
	@echo 'th, td { border: 1px solid #ddd; padding: 0.5rem; text-align: left; }' >> $@
	@echo 'th { background: #f5f5f5; }' >> $@
	@echo 'code { background: #f4f4f4; padding: 0.2rem 0.4rem; border-radius: 3px; }' >> $@
	@echo 'pre { background: #f4f4f4; padding: 1rem; overflow-x: auto; }' >> $@
	@echo 'a { color: #0066cc; }' >> $@

# Print CSS for PDF (A4, 1cm, two columns)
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

# Simple index page for the web version
$(WEB_DIR)/index.html:
	@echo '<!DOCTYPE html>' > $@
	@echo '<html lang="en"><head><meta charset="utf-8"><title>Basic Fantasy RPG Translated</title><link rel="stylesheet" href="style.css"></head><body>' >> $@
	@echo '<h1>Basic Fantasy RPG — Translated Supplements</h1>' >> $@
	@echo '<h2>Spellcaster Options / Opciones de Conjuradores</h2>' >> $@
	@echo '<ul>' >> $@
	@echo '<li><a href="spellcaster_options.en.html">English</a></li>' >> $@
	@echo '<li><a href="spellcaster_options.es.html">Castellano</a></li>' >> $@
	@echo '</ul>' >> $@
	@echo '<p><small>Generated from Markdown sources. License: CC BY-SA.</small></p>' >> $@
	@echo '</body></html>' >> $@

clean:
	rm -rf $(BUILD_DIR)

help:
	@echo "Targets:"
	@echo "  make all     - Generate PDF and web versions"
	@echo "  make pdf     - Generate PDF files only (via WeasyPrint)"
	@echo "  make web     - Generate HTML web version only"
	@echo "  make clean   - Remove build directory"
	@echo "  make help    - Show this help"
	@echo ""
	@echo "Requirements: pandoc and weasyprint"
