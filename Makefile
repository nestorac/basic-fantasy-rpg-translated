# Makefile for generating PDF and web versions of the translated supplements
# Requires: pandoc, and a PDF engine (xelatex recommended)
# Install: sudo apt install pandoc texlive-xetex (or equivalent)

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

# LaTeX header that allows longtable inside multicols by temporarily
# exiting two-column mode for tables
define LATEX_HEADER
\\usepackage{multicol}
\\usepackage{etoolbox}
\\AtBeginEnvironment{longtable}{\\end{multicols}}
\\AtEndEnvironment{longtable}{\\begin{multicols}{2}}
endef
export LATEX_HEADER

# Pandoc options for PDF (A4, 1cm margins, two columns via multicol)
PANDOC_PDF_OPTS := --pdf-engine=xelatex \
	-V papersize=a4 \
	-V geometry:margin=1cm \
	-V documentclass=article \
	-V fontsize=10pt \
	--toc \
	--toc-depth=2 \
	-V header-includes="$$LATEX_HEADER" \
	-V include-before="\\begin{multicols}{2}" \
	-V include-after="\\end{multicols}"

PANDOC_HTML_OPTS := --standalone \
	--toc \
	--toc-depth=2 \
	--css=style.css \
	--metadata title="Spellcaster Options"

.PHONY: all pdf web clean dirs help

all: pdf web

pdf: dirs $(EN_PDF) $(ES_PDF)

web: dirs $(EN_HTML) $(ES_HTML) $(WEB_DIR)/style.css $(WEB_DIR)/index.html

dirs:
	mkdir -p $(PDF_DIR) $(WEB_DIR)

# PDF targets
$(EN_PDF): $(EN_MD)
	pandoc $< -o $@ $(PANDOC_PDF_OPTS) -V lang=en

$(ES_PDF): $(ES_MD)
	pandoc $< -o $@ $(PANDOC_PDF_OPTS) -V lang=es -V mainfont="DejaVu Sans"

# HTML targets
$(EN_HTML): $(EN_MD)
	pandoc $< -o $@ $(PANDOC_HTML_OPTS) --metadata lang=en

$(ES_HTML): $(ES_MD)
	pandoc $< -o $@ $(PANDOC_HTML_OPTS) --metadata lang=es --metadata title="Opciones de Conjuradores"

# Simple CSS for the web version
$(WEB_DIR)/style.css:
	@echo 'body { font-family: system-ui, -apple-system, sans-serif; max-width: 800px; margin: 2rem auto; padding: 0 1rem; line-height: 1.6; color: #333; }' > $@
	@echo 'h1, h2, h3 { color: #1a1a1a; }' >> $@
	@echo 'table { border-collapse: collapse; width: 100%; margin: 1rem 0; }' >> $@
	@echo 'th, td { border: 1px solid #ddd; padding: 0.5rem; text-align: left; }' >> $@
	@echo 'th { background: #f5f5f5; }' >> $@
	@echo 'code { background: #f4f4f4; padding: 0.2rem 0.4rem; border-radius: 3px; }' >> $@
	@echo 'pre { background: #f4f4f4; padding: 1rem; overflow-x: auto; }' >> $@
	@echo 'a { color: #0066cc; }' >> $@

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
	@echo "  make pdf     - Generate PDF files only"
	@echo "  make web     - Generate HTML web version only"
	@echo "  make clean   - Remove build directory"
	@echo "  make help    - Show this help"
