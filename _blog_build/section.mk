# Loaded immediately after each section manifest.
source_prefix := $(if $(BLOG_SECTION),,../$(project)/blogs/)
markdown := $(addprefix $(source_prefix),$(addsuffix .md,$(posts)))
local_markdown += $(markdown)
$(markdown): $(manifest)
section_filters := $(addprefix $(source_prefix),$(markdown_filters))
$(markdown): $(section_filters)
$(markdown): private filter_options := $(foreach script,$(section_filters),--markdown-filter "$(abspath $(script))")
ifeq ($(site_asset_links),yes)
$(markdown): private asset_option := --site-asset-links
endif

ifndef BLOG_SECTION
published := $(addprefix $(DRAFTS_DIR)/,$(addsuffix .md,$(posts)))
all: $(published)
$(published): $(DRAFTS_DIR)/%.md: $(source_prefix)%.md | $(DRAFTS_DIR)
	cp "$<" "$@"

ifeq ($(sync_notebooks),yes)
notebook_dir := assets/notebooks/$(project)
notebooks := $(addprefix $(notebook_dir)/,$(addsuffix .ipynb,$(posts)))
sync_target := sync-$(basename $(notdir $(manifest)))-notebooks
.PHONY: $(sync_target)
$(sync_target): $(notebooks)
$(notebooks): $(notebook_dir)/%.ipynb: $(source_prefix)%.ipynb
	mkdir -p "$(@D)"
	cp "$<" "$@"
endif
endif

site_asset_links :=
sync_notebooks :=
markdown_filters :=
