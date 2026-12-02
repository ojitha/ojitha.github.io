.DEFAULT_GOAL := all

VENV := ../notebooks/jupyter/.venv
export PATH := $(abspath $(VENV))/bin:$(PATH)

# Variables
DRAFTS_DIR = ./_posts

md_targets :=

# Markdown copy rule
define md-copy
$(DRAFTS_DIR)/$1.md : $2/$1.md | $(DRAFTS_DIR)
	@echo "-------------------------"
	@echo "copy $$< -> $$@"
	cp $$< $$@
	@echo "-------------------------"
endef

# $(call register-section,SOURCE_DIR,STEMS)
define register-section
md_targets    += $$(foreach s,$2,$$(DRAFTS_DIR)/$$(s).md)
$$(foreach s,$2,$$(eval $$(call md-copy,$$(s),$1)))

# Build the source .md from its .ipynb via the sibling repo's Makefile
$1/%.md: $1/%.ipynb $1/Makefile
	$$(MAKE) -C $1 $$*.md
endef

# Default: include everything. Override with `make SECTION=scala2`
SECTION ?= all

ifeq ($(SECTION),all)
  include $(wildcard makefiles/*.mk)
else
  include makefiles/$(SECTION).mk
endif

# All target
all: $(md_targets)

# Directory creation rule
$(DRAFTS_DIR):
	@echo "Creating drafts directory..."
	mkdir -p $(DRAFTS_DIR)

.PHONY: all
