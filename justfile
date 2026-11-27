# Default recipe
default: switch

# Load .env
set dotenv-load
set dotenv-override

name := env_var_or_default("name", "workstation")
device := env_var_or_default("device", "nixos")
keep_garbage := env_var_or_default("keep", "10d")
switch_command := if device == "nixos" { "sudo nixos-rebuild" } else { "nix-on-droid" }
clean_command := if device == "nixos" { "sudo nix-collect-garbage" } else { "nix-collect-garbage" }

# Update every input of the current machine (full system update)
update:
    nix flake update --flake ./machine/{{ name }}
    just switch

#   just bump duh            -> update all of duh's inputs
#   just bump duh nixpkgs    -> update only duh's nixpkgs input
# Refreshes subflakes/<name>/flake.lock (what importers get), then pulls those pins into the machine lock.
# Upgrade one subflake by name
bump subflake *inputs:
    test -f ./subflakes/{{ subflake }}/flake.nix || (echo "no such subflake: {{ subflake }}" && exit 1)
    cd ./subflakes/{{ subflake }} && nix flake update {{ inputs }}
    nix flake update {{ subflake }} --flake ./machine/{{ name }}
    @echo "Pinned. Run 'just switch' to deploy, and commit subflakes/{{ subflake }}/flake.lock + machine/{{ name }}/flake.lock."

# Upgrade every subflake, then pull all their pins into the current machine's lock
bump-all:
    #!/usr/bin/env bash
    set -uo pipefail
    failed=()
    for dir in ./subflakes/*/; do
        sub=$(basename "$dir")
        [ -f "$dir/flake.nix" ] || continue
        echo "==> $sub"
        (cd "$dir" && nix flake update) || failed+=("$sub")
    done
    # Only the subflakes this machine actually imports
    machine_inputs=$(nix flake metadata --json ./machine/{{ name }} | jq -r '.locks.nodes.root.inputs | keys[]')
    subs=()
    for sub in $machine_inputs; do
        [ -f "./subflakes/$sub/flake.nix" ] && subs+=("$sub")
    done
    echo "==> machine/{{ name }} (${#subs[@]} subflakes)"
    nix flake update "${subs[@]}" --flake ./machine/{{ name }} || failed+=("machine/{{ name }}")
    if [ ${#failed[@]} -gt 0 ]; then
        echo "FAILED: ${failed[*]}"
        exit 1
    fi
    echo "All pinned. Run 'just switch' to deploy, then commit the flake.lock changes."

rollback:
    git checkout $(git rev-list -n 2 HEAD -- ./machine/{{ name }}/flake.lock | tail -n 1) -- ./machine/{{ name }}/flake.lock

switch:
    -rm /home/dan/.openclaw/openclaw.json.hm-backup

    {{ switch_command }} switch \
        --keep-going \
        --flake ./machine/{{ name }}#subflake

    -sudo systemctl restart wg-quick-wg0
    -timeout 2 i3-msg restart
    -sudo udevadm control --reload
    -sudo udevadm trigger
    # -sudo systemctl restart n8n.service &

clean:
    {{ clean_command }} --delete-older-than {{ keep_garbage }}

firmware:
    fwupdmgr refresh --force
    fwupdmgr get-updates
    fwupdmgr update

build-image machine:
    nix build ./machine/{{ machine }}#nixosConfigurations.subflake.config.system.build.images.sd-card \
        --keep-going

write device machine: (build-image machine)
    sudo dd status=progress conv=fsync \
      if=$(ls ./result/iso/nixos-*-linux.iso) \
      of=/dev/{{ device }}
    sync
    sudo eject /dev/{{ device }}

list-build machine:
    nix eval --json ./machine/{{ machine }}#nixosConfigurations.subflake.config.system.build.images --apply builtins.attrNames

build machine variant:
    nix build --show-trace ./machine/{{ machine }}#nixosConfigurations.subflake.config.system.build.images.{{ variant }}

vulcheck:
    nix-shell -p vulnix --run "vulnix --system -w https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/services/security/vulnix-whitelist.toml" 2>&1 | tee vulcheck_$(date +%Y-%m-%d)

fix:
    nix-store --verifu --fix-broken --repair

usb-status:
    bash /etc/nixos/scripts/usb-status.sh

usb-watch:
    bash /etc/nixos/scripts/usb-watch.sh
