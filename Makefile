# lu-thesis-template/Makefile

### BEGIN USER CONFIG — safe to edit ###
THESIS_NAME  = mythesis
CHAPTERS_DIR = chapters

KAPPA_TEX    = example/kappa_body.tex

PAPER1_DIR   = example
PAPER1_TEX   = $(PAPER1_DIR)/paper1.tex

# Add more papers following the same pattern:
# PAPER2_DIR = ../../my_second_paper
# PAPER2_TEX = $(PAPER2_DIR)/paper.tex
### END USER CONFIG ###

.PHONY: all extract clean screen print quick-screen quick-print

# Auto-install missing TeX packages during compilation
define compile_with_autoinstall
	@for i in $$(seq 1 10); do \
		latexmk -xelatex -interaction=nonstopmode -f $(1) -jobname=$(2) thesis.tex 2>&1 | tee .build.log; \
		missing=$$(grep "File \`.*\.sty' not found" .build.log | sed "s/.*File .\(.*\)\.sty.*/\1/" | sort -u); \
		if [ -z "$$missing" ]; then break; fi; \
		echo "Installing missing packages: $$missing"; \
		tlmgr install $$missing; \
	done
	@rm -f .build.log
endef

# Cleanup auxiliary files unless DEBUG_TEX=1 is set
ifndef DEBUG_TEX
define cleanup_aux
	@rm -f $(1).aux $(1).bbl $(1).bcf $(1).blg $(1).fdb_latexmk \
	       $(1).fls $(1).log $(1).run.xml $(1).toc $(1).xdv $(1).out
endef
else
define cleanup_aux
endef
endif

# === Default: extract and build for screen ===
all: quick-screen

### BEGIN EXTRACT CONFIG — safe to edit ###
# One line per paper. Add or remove to match your paper count.
# Kappa extraction is commented out because the example kappa body has no
# \begin{document} wrapper. Uncomment once you point KAPPA_TEX at a real .tex file.
extract:
	mkdir -p $(CHAPTERS_DIR)
	# ./extract_body.sh $(KAPPA_TEX)  $(CHAPTERS_DIR)/kappa_body.tex  kappa || true
	./extract_body.sh $(PAPER1_TEX) $(CHAPTERS_DIR)/paper1_body.tex p1    || true
	# ./extract_body.sh $(PAPER2_TEX) $(CHAPTERS_DIR)/paper2_body.tex p2  || true
### END EXTRACT CONFIG ###

# === Build thesis ===
screen: extract
	$(call compile_with_autoinstall,,$(THESIS_NAME))
	$(call cleanup_aux,$(THESIS_NAME))

print: extract
	$(call compile_with_autoinstall,-pretex='\def\printversion{}' -usepretex,$(THESIS_NAME)-print)
	$(call cleanup_aux,$(THESIS_NAME)-print)

quick-screen:
	$(call compile_with_autoinstall,-g,$(THESIS_NAME))
	$(call cleanup_aux,$(THESIS_NAME))

quick-print:
	$(call compile_with_autoinstall,-g -pretex='\def\printversion{}' -usepretex,$(THESIS_NAME)-print)
	$(call cleanup_aux,$(THESIS_NAME)-print)

### BEGIN PIPELINE CONFIG — safe to edit ###
# Uncomment and configure if your papers have build pipelines.
# Supported tools: pixi, make, snakemake, latexmk, or any shell command.
#
# render-paper1:
# 	cd $(PAPER1_DIR) && pixi run -e repro paper
#
# pipeline-paper1:
# 	cd $(PAPER1_DIR) && pixi run -e dev paper
### END PIPELINE CONFIG ###

clean:
	latexmk -c
	rm -rf "$$(biber --cache)" 2>/dev/null || true
	rm -f $(CHAPTERS_DIR)/*_body.tex
	rm -f $(THESIS_NAME).* $(THESIS_NAME)-print.*
