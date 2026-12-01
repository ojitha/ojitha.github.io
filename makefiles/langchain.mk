PyTipsBlogsDir := ../learn-langgraph/blogs
PyTipsBlogsSources := 2025-09-05-LangGrapStudioExample \
	 2025-09-06-Python_Type_Annotation \
	 2026-11-07-LangchainOnBedrock \
	 2026-11-09-LangcainDeepAgent
md_targets += $(foreach wrd,$(PyTipsBlogsSources),$(DRAFTS_DIR)/$(wrd).md)
asset_targets += $(foreach wrd,$(PyTipsBlogsSources),$(ASSETS_DIR)/$(wrd))

# $(foreach element,$(PyTipsBlogsSources),$(eval $(call md-copy,$(element),$(PyTipsBlogsDir))))
# $(foreach element,$(PyTipsBlogsSources),$(eval $(call assets-copy,$(element),$(PyTipsBlogsDir))))
$(eval $(call register-section,$(PyTipsBlogsDir),$(PyTipsBlogsSources)))