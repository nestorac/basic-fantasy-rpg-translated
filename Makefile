# Makefile for generating PDF and web versions from Markdown sources
# For each manual listed in manuals.txt, for each language MD (*.xx.md):
#   - PDF is generated via intermediate HTML + WeasyPrint (A4, 1cm margins, two columns)
#   - HTML is generated with pandoc
# Requires: pandoc and weasyprint

BUILD_DIR := build
WEB_DIR := $(BUILD_DIR)/web
PDF_DIR := $(BUILD_DIR)/pdf

# List of manuals (directories) from manuals.txt
MANUALS := $(shell cat manuals.txt 2>/dev/null | grep -v '^#' | grep -v '^$$')

.PHONY: all pdf web clean dirs help index css resources

all: pdf web

dirs:
	mkdir -p $(PDF_DIR) $(WEB_DIR)

css: $(WEB_DIR)/style.css $(PDF_DIR)/print.css

# Copy image resources from each manual so relative paths work
resources: dirs
	@for m in $(MANUALS); do \
		if [ -d "$$m/img" ]; then \
			mkdir -p $(PDF_DIR)/img $(WEB_DIR)/img; \
			cp -a "$$m/img/." $(PDF_DIR)/img/; \
			cp -a "$$m/img/." $(WEB_DIR)/img/; \
		fi; \
	done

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
	@echo 'body { font-family: "Liberation Serif", "DejaVu Serif", serif; font-size: 10pt; line-height: 1.35; color: #000; column-count: 2; column-gap: 0.8cm; text-align: justify; hyphens: auto; -weasy-hyphens: auto; }' >> $@
	@echo 'h1 { column-span: all; font-size: 18pt; margin-top: 0; text-align: left; hyphens: none; }' >> $@
	@echo 'h2 { column-span: all; font-size: 14pt; margin-top: 1.2em; border-bottom: 1px solid #ccc; text-align: left; hyphens: none; }' >> $@
	@echo 'h3 { font-size: 12pt; margin-top: 1em; text-align: left; hyphens: none; }' >> $@
	@echo 'table { border-collapse: collapse; width: 100%; margin: 0.6em 0; font-size: 9pt; break-inside: avoid; text-align: left; hyphens: none; }' >> $@
	@echo 'th, td { border: 1px solid #666; padding: 0.25em 0.4em; text-align: left; }' >> $@
	@echo 'th { background: #eee; }' >> $@
	@echo 'ul, ol { margin: 0.4em 0; padding-left: 1.2em; }' >> $@
	@echo 'p { margin: 0.4em 0; }' >> $@
	@echo 'nav, .toc { column-span: all; margin-bottom: 1em; text-align: left; hyphens: none; }' >> $@

# Resource path for pandoc (current dir + manuals)
RESOURCE_PATH := $(shell echo ". $(MANUALS)" | tr ' ' ':')

PANDOC_WEB_OPTS := --standalone --toc --toc-depth=2 --css=style.css --resource-path=$(RESOURCE_PATH)
# No --toc for PDF intermediate HTML: accented Spanish headings produce broken anchors
PANDOC_PDF_HTML_OPTS := --standalone --css=print.css --resource-path=$(RESOURCE_PATH)

# Generate everything: for each manual, for each language MD
pdf web: dirs resources css
	@for m in $(MANUALS); do \
		echo "=== Manual: $$m ==="; \
		for md in $$m/*.*.md; do \
			[ -f "$$md" ] || continue; \
			base=$$(basename "$$md" .md); \
			lang=$${base##*.}; \
			title=$$(head -n 30 "$$md" | grep -m1 '^# ' | sed 's/^# //' || echo "$$base"); \
			echo "  Language: $$lang ($$base)"; \
			\
			# PDF (via intermediate HTML + WeasyPrint) \
			echo "    -> PDF"; \
			pandoc "$$md" -o $(PDF_DIR)/$$base.html $(PANDOC_PDF_HTML_OPTS) --metadata title="$$title" --metadata lang=$$lang; \
			weasyprint $(PDF_DIR)/$$base.html $(PDF_DIR)/$$base.pdf; \
			rm -f $(PDF_DIR)/$$base.html; \
			\
			# Web HTML \
			echo "    -> HTML"; \
			pandoc "$$md" -o $(WEB_DIR)/$$base.html $(PANDOC_WEB_OPTS) --metadata title="$$title" --metadata lang=$$lang; \
		done; \
	done
	@# Build index after all HTMLs exist
	@$(MAKE) index

# Dynamic index listing all generated HTML files
index: $(WEB_DIR)/index.html

$(WEB_DIR)/index.html: dirs css
	@echo '<!DOCTYPE html>' > $@
	@echo '<html lang="en"><head><meta charset="utf-8"><title>Basic Fantasy RPG Translated</title><link rel="stylesheet" href="style.css"></head><body>' >> $@
	@echo '<h1>Basic Fantasy RPG — Translated Supplements</h1>' >> $@
	@echo '<ul>' >> $@
	@for m in $(MANUALS); do \
		for md in $$m/*.*.md; do \
			[ -f "$$md" ] || continue; \
			base=$$(basename "$$md" .md); \
			lang=$${base##*.}; \
			name=$${base%.*}; \
			echo "<li><a href=\"$$base.html\">$$name ($$lang)</a></li>" >> $@; \
		done; \
	done
	@echo '</ul>' >> $@
	@echo '<p><small>Generated from Markdown sources. License: CC BY-SA.</small></p></body></html>' >> $@

clean:
	rm -rf $(BUILD_DIR)

help:
	@echo "Targets: all, pdf, web, clean, help"
	@echo "For each manual in manuals.txt, for each language MD (*.xx.md):"
	@echo "  generates PDF (WeasyPrint, A4, 1cm margins, two columns, justified + hyphenated) and HTML."
