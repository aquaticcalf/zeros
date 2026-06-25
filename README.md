# zeros

this is my nixos config rebuilt around three things i can mix and match:

1. a machine in `hosts/`
2. an operating-system user in `users/`
3. that user's home-manager config

`lib/wire.nix` is the small factory that plugs those pieces together. reusable
system behavior stays in `modules/system/`, reusable home behavior stays in
`modules/home/`, and a host or user only says what it wants enabled.

the host and home files are meant to read like manifests. almost every feature
ends in `.enable = true` and owns its implementation in a module. values that
describe identity or compatibility - hostname and state versions - stay as
values because turning those into booleans would hide what they actually mean.

## the machine

the current machine is `vixen`. that name is used everywhere on purpose:

- flake output: `nixosConfigurations.vixen`
- machine folder: `hosts/vixen/`
- hostname: `vixen`
- rebuild target: `.#vixen`

## commands

```sh
make build
make test
make switch
make update
make fmt
```

the fish shortcuts are `nrs`, `nrt`, and `nfu`. they all point at `~/zeros`
and the `vixen` output.

## layout

```text
zeros/
├── flake.nix            # dependencies and machine outputs
├── lib/wire.nix         # connects a host, os user, and home user
├── hosts/vixen/         # only things specific to this machine
├── users/sam/           # os account and home-manager choices
├── modules/system/      # reusable root/system capabilities
├── modules/home/        # reusable user-space capabilities
└── pkgs/                # my packages added through one overlay
```
