.DEFAULT_GOAL := help

.PHONY: help darwin-bootstrap darwin-switch darwin-update nixos-switch nixos-update home-switch home-update

help:
	@printf '%s\n' \
	  'make darwin-bootstrap - first activation on a fresh Mac' \
	  'make darwin-switch  - activate the macOS configuration' \
	  'make darwin-update  - update inputs and activate macOS' \
	  'make nixos-switch   - activate the NixOS laptop configuration' \
	  'make nixos-update   - update inputs and activate NixOS' \
	  'make home-switch    - activate the standalone Linux Home Manager configuration' \
	  'make home-update    - update inputs and activate standalone Home Manager'

# macOS (nix-darwin)
# Fresh Mac: install Nix + Homebrew first, then run this once (there's no
# darwin-rebuild yet); afterwards use `make darwin-switch`.
darwin-bootstrap:
	sudo nix --extra-experimental-features 'nix-command flakes' run nix-darwin/master#darwin-rebuild -- switch --flake .#Roberts-MBP

darwin-switch:
	sudo darwin-rebuild switch --flake .#Roberts-MBP

darwin-update:
	nix flake update
	sudo darwin-rebuild switch --flake .#Roberts-MBP

# NixOS laptop
nixos-switch:
	sudo nixos-rebuild switch --flake .#nixos-laptop

nixos-update:
	nix flake update
	sudo nixos-rebuild switch --flake .#nixos-laptop

# Any other Linux (e.g. Ubuntu) with Nix installed
home-switch:
	nix run home-manager -- switch --flake .#robertmccrary-x86_64-linux

home-update:
	nix flake update
	nix run home-manager -- switch --flake .#robertmccrary-x86_64-linux
