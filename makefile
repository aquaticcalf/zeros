# the selected host keeps its own rebuild name
NIXNAME ?= $(shell nix eval --impure --raw --expr 'import ((import ./selection.nix).host + "/config.nix")' --apply 'config: config.name')

# build and make the new generation the default after reboot
switch:
	sudo nixos-rebuild switch --flake ".#$(NIXNAME)"

# activate temporarily - rebooting returns to the previous boot generation
test:
	sudo nixos-rebuild test --flake ".#$(NIXNAME)"

# evaluate and build without changing the running machine
build:
	nixos-rebuild build --flake ".#$(NIXNAME)"

# update nixpkgs and home-manager revisions in flake.lock
update:
	nix flake update

# each custom package owns the script for finding its newest release
update-apps:
	@for f in pkgs/*/update.sh; do \
		if [ -x "$$f" ]; then (cd "$$(dirname "$$f")" && bash update.sh); fi; \
	done

# update custom applications before rebuilding everything
rebuild: update-apps switch

# remove old system and user generations from the nix store
clean:
	sudo nix-collect-garbage -d
	nix-collect-garbage -d

# nix fmt expects the files as arguments, so find supplies all nix files
fmt:
	nix fmt -- $$(find . -name '*.nix' -not -path '*/.git*')

diff:
	nixos-rebuild build --flake ".#$(NIXNAME)" && nix-diff /run/current-system ./result

.PHONY: switch test build update update-apps rebuild clean fmt diff
