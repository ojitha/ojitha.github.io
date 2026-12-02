LLMTUNINGBlogsDir := ../LLMTuning/blogs
LLMTUNINGBlogsSources := 2026-03-07-ContainerRocm \
	2026-05-05-Gemma4 \
	2026-03-11-vLLMDeepSeek \
	2026-11-29-MLInPython

$(eval $(call register-section,$(LLMTUNINGBlogsDir),$(LLMTUNINGBlogsSources)))
