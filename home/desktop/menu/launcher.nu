use actions.nu run-action
use catalog.nu [actions categories]
use common.nu confirm

def launcher-rows [] {
    let groups = (categories)
    actions | where {|action| $action.kind != 'calculator' and $action.id != 'apps' } | each {|action|
        let group = ($groups | where id == $action.group | first | get label)
        # The v5.6 provider passes this row inside single quotes in its exec template.
        # Strip the second placeholder too, so Noctalia never expands query text here.
        let line = (
            [$action.label $"($group) · ($action.description)"]
            | str join (char tab)
            | str replace --all "'" "’"
            | str replace --all '{query}' 'query'
            | str replace --regex --all '[\r\n]' ' '
        )
        $action | insert line $line
    }
}

export def main [mode: string, value: string] {
    if $mode == 'entries' {
        print (launcher-rows | get line | str join (char nl))
        return
    }

    let matches = match $mode {
        run => { launcher-rows | where line == $value }
        action => { actions | where id == $value }
        _ => { error make {msg: 'Use shadow launcher entries, run or action'} }
    }
    if ($matches | length) != 1 { error make {msg: 'Unknown or ambiguous desktop action'} }
    let action = $matches.0

    with-env {SHADOW_NATIVE_PICKER: '1'} {
        try {
            if $action.confirm and not (confirm $action.description) { return }
            if $action.terminal {
                ^ghostty -e shadow terminal $action.id
            } else {
                run-action $action.id
            }
        } catch {|error|
            ^notify-send --urgency=critical 'Desktop action failed' $error.msg
            error make {msg: $error.msg}
        }
    }
}
