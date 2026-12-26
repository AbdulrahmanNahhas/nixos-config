function system_status
    set -l batteries
    for battery in /sys/class/power_supply/BAT*
        set -l watts null
        if test -r "$battery/power_now"
            set watts (math -s 6 (cat "$battery/power_now") / 1000000)
        else if test -r "$battery/current_now"; and test -r "$battery/voltage_now"
            set watts (math -s 6 (cat "$battery/current_now") x (cat "$battery/voltage_now") / 1000000000000)
        end
        set -a batteries (jq -nc --arg battery (path basename "$battery") \
            --arg capacity (cat "$battery/capacity") --arg status (cat "$battery/status") \
            --argjson watts (default_arg null $watts) '{$battery, $capacity, $status, $watts}')
    end
    set -l gpus
    for vendor in /sys/bus/pci/devices/*/vendor
        if test (cat "$vendor") = 0x10de
            set -l device (path dirname "$vendor")
            set -a gpus (jq -nc --arg device (path basename "$device") \
                --arg runtime (probe cat "$device/power/runtime_status") '{$device, $runtime}')
        end
    end
    set -l travel_saved false
    if test -e (shadow_state)/travel.json
        set travel_saved true
    end

    jq -n --arg compositor (compositor) \
        --arg running_system "$(probe readlink -f /run/current-system)" \
        --arg boot_default "$(probe readlink -f /nix/var/nix/profiles/system)" \
        --arg configuration "$(probe git -C /saved/nixos-config status --short)" \
        --arg failed_services "$(probe systemctl --failed --no-legend --no-pager)" \
        --arg failed_user_services "$(probe systemctl --user --failed --no-legend --no-pager)" \
        --arg storage "$(probe df -h /nix /saved /home /tmp)" \
        --arg power_profile "$(probe powerprofilesctl get)" \
        --argjson battery "$(printf '%s\n' $batteries | jq -s .)" \
        --argjson nvidia_pci_functions "$(printf '%s\n' $gpus | jq -s .)" \
        --argjson travel_saved "$travel_saved" \
        --arg nh "$(probe nh --version)" \
        '{$compositor, $running_system, $boot_default, $configuration, $failed_services,
          $failed_user_services, $storage, $power_profile, $battery, $nvidia_pci_functions,
          $travel_saved, $nh}'
end

function nix_action --argument-names action
    set -l flake /saved/nixos-config
    set -l args $argv[2..-1]
    switch "$action"
        case check
            nix flake check "$flake" $args
        case build test switch boot
            nh os "$action" "$flake" --ask $args
        case update
            echo 'Updates flake.lock and builds. It does not activate the result.'
            read -P 'Update inputs and build? [y/N] ' -l answer
            string match -qi y -- "$answer"; or return 0
            nh os build "$flake" --update --ask $args
        case input
            set -l name $args[1]
            if not set -q name[1]
                read -P 'Input to update: ' name; or return 0
            end
            if not jq -e --arg name "$name" '.nodes.root.inputs | has($name)' "$flake/flake.lock" >/dev/null
                shadow_error 'Choose an input declared in flake.lock'
                return 1
            end
            echo "Updates $name in flake.lock and builds without activation."
            read -P 'Continue? [y/N] ' -l answer
            string match -qi y -- "$answer"; or return 0
            nh os build "$flake" --update-input "$name" --ask $args[2..-1]
        case generations
            nh os info $args
        case rollback
            nh os rollback --ask $args
        case clean-preview
            nh clean all --dry --keep 5 --keep-since 14d --no-gcroots $args
        case clean
            nh clean all --ask --keep 5 --keep-since 14d --no-gcroots $args
        case search options
            set -l target packages
            if test "$action" = options
                set target options
            end
            nh search "$target" $args
        case optimise
            read -P 'Deduplicate store files? [y/N] ' -l answer
            string match -qi y -- "$answer"; or return 0
            sudo nix store optimise
        case '*'
            shadow_error "Unknown NixOS action: $action"
            return 1
    end
    set -l result $status
    if test $result -ne 0
        shadow_error "NixOS operation failed (exit $result)"
    end
    return $result
end
