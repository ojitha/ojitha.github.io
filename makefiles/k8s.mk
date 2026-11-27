K8sBlogsDir := ../learn-k8s/blogs
K8sBlogsSources := 2026-01-03-K8sIntro \
	2026-11-03-K8sObjectModel \
	2026-11-18-EKSIntro \
	2026-11-20-DLIntro \
	2026-11-27-ArgoCDPart1

md_targets += $(foreach wrd,$(K8sBlogsSources),$(DRAFTS_DIR)/$(wrd).md)
asset_targets += $(foreach wrd,$(K8sBlogsSources),$(ASSETS_DIR)/$(wrd))

# $(foreach element,$(K8sBlogsSources),$(eval $(call md-copy,$(element),$(K8sBlogsDir))))
# $(foreach element,$(K8sBlogsSources),$(eval $(call assets-copy,$(element),$(K8sBlogsDir))))

$(eval $(call register-section,$(K8sBlogsDir),$(K8sBlogsSources)))