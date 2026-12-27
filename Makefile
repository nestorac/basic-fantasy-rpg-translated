# Makefile for generating PDF and web versions of the translated supplements
# Requires: pandoc and weasyprint
# Install:
#   sudo apt install pandoc
#   pip install weasyprint
#   (or: sudo apt install weasyprint)

# Directories
BUILD_DIR := build
WEB_DIR := $(BUILD_DIR)/web
PDF_DIR := $(BUILD_DIR)/pdf

# Supplements
SUPPLEMENTS := spellcaster thief-options-supplement

# Per-supplement source names (basename without lang)
spellcaster_BASE := spellcaster_options
thief-options-supplement_BASE := thief-options-supplement

# Languages
LANGS := en es

.PHONY: all pdf web clean dirs help index css

all: pdf web

pdf: dirs $(foreach s,$(SUPPLEMENTS),$(foreach l,$(LANGS),pdf-$(s)-$(l)))

web: dirs css index $(foreach s,$(SUPPLEMENTS),$(foreach l,$(LANGS),web-$(s)-$(l)))

dirs:
	mkdir -p $(PDF_DIR) $(WEB_DIR)

css: $(WEB_DIR)/style.css $(PDF_DIR)/print.css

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
index: $(WEB_DIR)/index.html

$(WEB_DIR)/index.html:
	@echo '<!DOCTYPE html>' > $@
	@echo '<html lang="en"><head><meta charset="utf-8"><title>Basic Fantasy RPG Translated</title><link rel="stylesheet" href="style.css"></head><body>' >> $@
	@echo '<h1>Basic Fantasy RPG — Translated Supplements</h1>' >> $@
	@echo '<h2>Spellcaster Options / Opciones de Conjuradores</h2>' >> $@
	@echo '<ul>' >> $@
	@echo '<li><a href="spellcaster_options.en.html">English</a></li>' >> $@
	@echo '<li><a href="spellcaster_options.es.html">Castellano</a></li>' >> $@
	@echo '</ul>' >> $@
	@echo '<h2>Thief Options Supplement / Suplemento de Opciones del Ladrón</h2>' >> $@
	@echo '<ul>' >> $@
	@echo '<li><a href="thief-options-supplement.en.html">English</a></li>' >> $@
	@echo '<li><a href="thief-options-supplement.es.html">Castellano</a> (when available)</li>' >> $@
	@echo '</ul>' >> $@
	@echo '<p><small>Generated from Markdown sources. License: CC BY-SA.</small></p>' >> $@
	@echo '</body></html>' >> $@

# Pandoc options
PANDOC_WEB_OPTS := --standalone --toc --toc-depth=2 --css=style.css
PANDOC_PDF_HTML_OPTS := --standalone --toc --toc-depth=2 --css=print.css

# Generic rules for each supplement and language
define make-targets
pdf-$(1)-$(2): $(PDF_DIR)/$($(1)_BASE).$(2).pdf

web-$(1)-$(2): $(WEB_DIR)/$($(1)_BASE).$(2).html

$(PDF_DIR)/$($(1)_BASE).$(2).html: $(1)/$($(1)_BASE).$(2).md $(PDF_DIR)/print.css
	pandoc $$< -o $$@ $(PANDOC_PDF_HTML_OPTS) --metadata title="$$(shell head -1 $$< | sed 's/^# //')" --metadata lang=$(2)

$(PDF_DIR)/$($(1)_BASE).$(2).pdf: $(PDF_DIR)/$($(1)_BASE).$(2).html
	weasyprint $$< $$@

$(WEB_DIR)/$($(1)_BASE).$(2).html: $(1)/$($(1)_BASE).$(2).md $(WEB_DIR)/style.css
	pandoc $$< -o $$@ $(PANDOC_WEB_OPTS) --metadata title="$$(shell head -1 $$< | sed 's/^# //')" --metadata lang=$(2)
endef

$(foreach s,$(SUPPLEMENTS),$(foreach l,$(LANGS),$(eval $(call make-targets,$(s),$(l)))))

clean:
	rm -rf $(BUILD_DIR)

help:
	@echo "Targets:"
	@echo "  make all     - Generate PDF and web versions for all supplements"
	@echo "  make pdf     - Generate PDF files only (via WeasyPrint)"
	@echo "  make web     - Generate HTML web version only"
	@echo "  make clean   - Remove build directory"
	@echo "  make help    - Show this help"
	@echo ""
	@echo "Requirements: pandoc and weasyprint"
	@echo "Note: Spanish versions require the corresponding .es.md files (generated via po4a)."
