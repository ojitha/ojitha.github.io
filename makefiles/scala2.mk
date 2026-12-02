Scala2BlogsDir := ../learn-scala2/blogs
Scala2BlogsSources := 2025-07-25-Scala-basics \
	2025-07-25-Scala-Collections \
	2025-10-24-Scala2Closures \
	2025-10-26-Scala2-Functors \
	2025-10-27-Scala-2-Collections \
	2025-10-31-Functional-Programming-Abstractions-in-Scala

$(eval $(call register-section,$(Scala2BlogsDir),$(Scala2BlogsSources)))
