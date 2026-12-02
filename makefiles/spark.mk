SparkBlogsDir := ../spark-algorithms/blogs
SparkBlogsSources := 2025-11-07-SparkDataset \
	2025-12-06-ICIJ-Fraud-Analysis

$(eval $(call register-section,$(SparkBlogsDir),$(SparkBlogsSources)))
