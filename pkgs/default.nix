# this is my package overlay
# it makes these local packages behave like normal nixpkgs packages
final: prev: {
  helium = final.callPackage ./helium/package.nix { };
  codex = final.callPackage ./codex/package.nix { };
  antigravity = final.callPackage ./antigravity/package.nix { };
}
