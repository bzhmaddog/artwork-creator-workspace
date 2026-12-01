# Artwork Creator workspace: the three repositories, cloned side by side.

GITHUB := git@github.com:bzhmaddog
REPOS  := artwork-creator-app artwork-creator-plugins artwork-creator-templates

.PHONY: bootstrap pull status

# Clone the repositories that are missing; leave the others alone.
bootstrap:
	@for r in $(REPOS); do \
		if [ -d "$$r/.git" ]; then echo "$$r: already cloned"; \
		else git clone "$(GITHUB)/$$r.git" "$$r" || exit 1; fi; \
	done

# Fast-forward the workspace and each repository's current branch. A repository that
# can't (no upstream, diverged) is reported and skipped; the target fails at the end.
pull:
	@failed=""; \
	for r in . $(REPOS); do \
		echo "== $$r ($$(git -C $$r branch --show-current))"; \
		git -C "$$r" pull --ff-only || failed="$$failed $$r"; \
	done; \
	if [ -n "$$failed" ]; then echo "not updated:$$failed" >&2; exit 1; fi

# Branch and uncommitted changes of each repository.
status:
	@for r in . $(REPOS); do \
		echo "== $$r ($$(git -C $$r branch --show-current))"; \
		git -C "$$r" status --short; \
	done
