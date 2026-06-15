###############################################
# i like the convenience of having a makefile #
###############################################

# nix fmt takes file names as argument,
# it's a bit weird
# that i have to provide all nix files to the nix fmt
# if not for this, i keep getting - "Warning: Bare invocation of nixfmt is deprecated."
fmt:
	nix fmt -- $$(find . -name '*.nix' -not -path '*/.git*')
