# All tooling runs in Docker (bind mount only, no named volumes),
# as the invoking user so generated files stay host-owned.

IMAGE := hugomods/hugo:latest
DOCKER := docker run --rm -u "$(shell id -u):$(shell id -g)" \
	-e HUGO_CACHEDIR=/tmp/hugo_cache -v "$(CURDIR)":/src $(IMAGE)
SERVE  := docker run --rm -u "$(shell id -u):$(shell id -g)" \
	-e HUGO_CACHEDIR=/tmp/hugo_cache -p 1313:1313 -v "$(CURDIR)":/src $(IMAGE)

all: serve

# Live preview at http://localhost:1313 (rebuilds on save, drafts + future posts shown)
serve:
	$(SERVE) hugo server --bind 0.0.0.0 --buildDrafts --buildFuture

# Production build into ./public (clean first to avoid stale output)
build: clean
	$(DOCKER) hugo --gc --minify

# Remove generated output (public/ may be root-owned from an old run; clean via container)
clean:
	$(DOCKER) sh -c 'rm -rf /src/public /src/resources /src/.hugo_build.lock'

.PHONY: all serve build clean
