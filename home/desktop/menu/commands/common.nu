export def state-dir [] {
    let base = ($env.XDG_STATE_HOME? | default ($env.HOME | path join '.local/state'))
    $base | path join noctalia shadow
}

export def read-json [path: path, fallback: any] {
    if ($path | path exists) { open --raw $path | from json } else { $fallback }
}

export def write-json [path: path, value: any] {
    mkdir ($path | path dirname)
    let temporary = ($path + '.tmp.' + (random uuid))
    $value | to json | save --force $temporary
    mv --force $temporary $path
}

export def probe [command: list<string>] {
    let result = (do { ^timeout 3s $command.0 ...($command | skip 1) } | complete)
    if $result.exit_code == 0 { $result.stdout | str trim } else { 'Unavailable' }
}

export def choose [title: string, rows: list<string>, --timeout: int = 0] {
    if ($rows | is-empty) { return null }
    let picker = ['noctalia' 'dmenu' '-p' $title]
    let command = if $timeout > 0 { ['timeout' '--kill-after=1s' $"($timeout)s"] | append $picker } else { $picker }
    let result = ($rows | str join (char nl) | ^($command.0) ...($command | skip 1) | complete)
    if $timeout > 0 and $result.exit_code in [124 137] {
        # Noctalia 5.6 keeps a pending picker open after its client disconnects.
        try { ^timeout 1s noctalia msg panel-close launcher | complete | ignore }
        return null
    }
    if $result.exit_code == 1 { return null }
    if $result.exit_code != 0 { error make {msg: $"Picker failed: ($result.stderr)"} }
    let selection = ($result.stdout | str replace --regex '\r?\n$' '')
    if $selection in $rows { $selection } else { null }
}

export def confirm [message: string] {
    (choose $message ['Cancel' 'Continue']) == 'Continue'
}

export def compositor [] {
    if (($env.XDG_CURRENT_DESKTOP? | default '' | str lowercase) | str contains 'umbriel') { 'umbriel' } else if ($env.NIRI_SOCKET? | is-not-empty) { 'niri' } else { 'unknown' }
}
