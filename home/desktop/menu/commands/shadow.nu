use catalog.nu actions
use common.nu confirm
use actions.nu [action-by-id run-action]
use system.nu *
use power.nu [travel focus-mode]
use wallpaper.nu wallpaper-action
use layout.nu [bar-layout panel-opacity]

def open-menu [category: string, toggle: bool] {
    let context = match $category {
        applications => { [] }
        search => { ['/actions'] }
        root => { ['/menu'] }
        _ => { [$"/menu ($category)"] }
    }
    let verb = if $toggle { 'panel-toggle' } else { 'panel-open' }
    ^noctalia msg $verb launcher ...$context
}

export def --wrapped main [...args: string] {
    if ($args.0? in ['--help' '-h']) or ($args.1? in ['--help' '-h']) {
        print 'shadow menu [category]         Open the desktop menu or a category'
        print 'shadow status [--json]         Running system, battery, GPU and storage summary'
        print 'shadow actions                 Action catalog as JSON'
        print 'shadow nix ACTION [ARGS]       check/build/test/switch/boot/update/input/generations/rollback/clean-preview/clean/search/options/optimise'
        print 'shadow layout [NAME]           main/traditional/cycle/refresh; omit NAME for picker'
        print 'shadow opacity [MODE]          solid/soft/toggle; omit MODE for picker'
        print 'shadow mode NAME               travel/restore/focus/presentation/focus-restore'
        print 'shadow wallpaper ACTION [KIND] picker/status/list/select/all/next/previous/random/history'
        print 'shadow run ID                  Run an action by its stable catalog ID'
        return
    }
    let command = ($args.0? | default 'menu')
    let rest = ($args | skip 1)
    match $command {
        toggle => { open-menu ($rest.0? | default 'root') true }
        menu => { open-menu ($rest.0? | default 'root') false }
        status => {
            let result = (system-status)
            if '--json' in $rest { $result | to json } else { $result | table --expand }
        }
        actions => { actions | to json }
        nix => { nix-action ($rest.0? | default 'generations') ...($rest | skip 1) }
        mode => {
            let mode = ($rest.0? | default 'travel')
            if $mode in [focus presentation focus-restore] {
                focus-mode (if $mode == 'focus-restore' { 'restore' } else { $mode })
            } else { travel $mode }
        }
        opacity => { panel-opacity ($rest.0? | default 'pick') }
        layout => { bar-layout ($rest.0? | default 'pick') }
        wallpaper => { wallpaper-action ($rest.0? | default 'status') ($rest.1? | default 'tag') }
        run => {
            let action = (action-by-id $rest.0)
            if not $action.confirm or (confirm $action.description) { run-action $action }
        }
        menu-run => {
            try {
                let action = (action-by-id $rest.0)
                if $action.confirm and not (confirm $action.description) { return }
                if $action.terminal {
                    ^ghostty -e shadow terminal $action.id
                } else {
                    run-action $action
                }
            } catch {|error|
                ^notify-send --urgency=critical 'Desktop action failed' $error.msg
                error make {msg: $error.msg}
            }
        }
        terminal => {
            let failed = (try { run-action (action-by-id $rest.0) | table --expand; false } catch {|error| print --stderr $error.msg; true })
            input 'Press Enter to close.' | ignore
            if $failed { exit 1 }
        }
        _ => { error make {msg: 'Usage: shadow [menu [category] | status [--json] | actions | nix ACTION | mode travel/restore | wallpaper ACTION | run ID]'} }
    }
}
