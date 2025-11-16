# Makefile for Skyedge Whitepaper
# Compiles main.tex to PDF

# Main LaTeX file (without extension)
MAIN = main

# Output PDF
PDF = $(MAIN).pdf

# LaTeX compiler
LATEX = pdflatex

# BibTeX compiler
BIBTEX = bibtex

# PDF viewer (platform dependent)
UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Linux)
    PDFVIEWER = xdg-open
endif
ifeq ($(UNAME_S),Darwin)
    PDFVIEWER = open
endif
ifeq ($(OS),Windows_NT)
    PDFVIEWER = start
endif

# Default target
.DEFAULT_GOAL := pdf

# Build the PDF (two passes to generate table of contents)
.PHONY: pdf
pdf:
	@echo "Building PDF..."
	$(LATEX) $(MAIN).tex
	$(LATEX) $(MAIN).tex
	@echo "PDF generated: $(PDF)"

# Full build with bibliography (multiple passes)
.PHONY: full
full:
	@echo "Full build with bibliography..."
	$(LATEX) $(MAIN).tex
	$(BIBTEX) $(MAIN)
	$(LATEX) $(MAIN).tex
	$(LATEX) $(MAIN).tex
	@echo "PDF generated with bibliography: $(PDF)"

# Clean auxiliary files
.PHONY: clean
clean:
	@echo "Cleaning auxiliary files..."
	rm -f $(MAIN).aux
	rm -f $(MAIN).log
	rm -f $(MAIN).out
	rm -f $(MAIN).toc
	rm -f $(MAIN).bbl
	rm -f $(MAIN).blg
	rm -f $(MAIN).synctex.gz
	rm -f $(MAIN).fdb_latexmk
	rm -f $(MAIN).fls
	@echo "Cleanup complete."

# Clean everything including PDF
.PHONY: cleanall
cleanall: clean
	@echo "Removing PDF..."
	rm -f $(PDF)
	@echo "All generated files removed."

# Rebuild from scratch
.PHONY: rebuild
rebuild: cleanall pdf

# Full rebuild with bibliography
.PHONY: rebuild-full
rebuild-full: cleanall full

# View the PDF
.PHONY: view
view: pdf
	@echo "Opening PDF..."
	$(PDFVIEWER) $(PDF)

# Continuous compilation (requires latexmk)
.PHONY: watch
watch:
	@echo "Starting continuous compilation..."
	@which latexmk > /dev/null || (echo "Error: latexmk not found. Install it with your TeX distribution." && exit 1)
	latexmk -pdf -pvc $(MAIN).tex

# Check for LaTeX installation
.PHONY: check
check:
	@echo "Checking LaTeX installation..."
	@which pdflatex > /dev/null && echo "✓ pdflatex found" || echo "✗ pdflatex not found - please install LaTeX"
	@which bibtex > /dev/null && echo "✓ bibtex found" || echo "✗ bibtex not found"
	@which latexmk > /dev/null && echo "✓ latexmk found (optional)" || echo "○ latexmk not found (optional, for watch mode)"

# Help target
.PHONY: help
help:
	@echo "Skyedge Whitepaper Makefile"
	@echo ""
	@echo "Available targets:"
	@echo "  make           - Build PDF with table of contents (two passes)"
	@echo "  make pdf       - Build PDF with table of contents (two passes)"
	@echo "  make full      - Full build with bibliography (multiple passes)"
	@echo "  make clean     - Remove auxiliary files"
	@echo "  make cleanall  - Remove all generated files including PDF"
	@echo "  make rebuild   - Clean and rebuild PDF"
	@echo "  make rebuild-full - Clean and full rebuild with bibliography"
	@echo "  make view      - Build and open PDF"
	@echo "  make watch     - Continuous compilation (requires latexmk)"
	@echo "  make check     - Check for required tools"
	@echo "  make help      - Show this help message"
