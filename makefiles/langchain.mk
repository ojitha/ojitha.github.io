PyTipsBlogsDir := ../learn-langgraph/blogs
PyTipsBlogsSources := 2025-09-05-LangGrapStudioExample \
	 2025-09-06-Python_Type_Annotation \
	 2026-11-07-LangchainOnBedrock \
	 2026-11-09-LangcainDeepAgent

$(eval $(call register-section,$(PyTipsBlogsDir),$(PyTipsBlogsSources)))
