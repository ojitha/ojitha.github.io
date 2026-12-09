.DEFAULT_GOAL := all

build_dir := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
site_dir := $(abspath $(build_dir)/..)
venv := $(site_dir)/../notebooks/jupyter/.venv
BLOG_IMAGES_DIR ?= $(site_dir)/../blog/assets/images
BLOG_IMAGES_URL ?= https://raw.githubusercontent.com/ojitha/blog/master/assets/images
DRAFTS_DIR ?= _posts

ifdef BLOG_SECTION
sections := $(site_dir)/makefiles/$(BLOG_SECTION).mk
else ifeq ($(SECTION),all)
sections := $(wildcard $(site_dir)/makefiles/*.mk)
else
sections := $(site_dir)/makefiles/$(SECTION).mk
endif

local_markdown :=
$(foreach manifest,$(sections),$(eval include $(manifest) $(build_dir)section.mk))

.DELETE_ON_ERROR:
.PHONY: all
$(local_markdown): %.md: %.ipynb $(addprefix $(build_dir),rules.mk section.mk convert.py prepare_figures.py custom_markdown.tpl)
	"$(venv)/bin/python" "$(build_dir)convert.py" "$<" "$(abspath $(BLOG_IMAGES_DIR))" "$(BLOG_IMAGES_URL)" $(asset_option) $(filter_options)

ifdef BLOG_SECTION
all: $(local_markdown)
.PHONY: clean
clean:
	$(RM) $(local_markdown)
else
$(DRAFTS_DIR):
	mkdir -p "$@"
endif
