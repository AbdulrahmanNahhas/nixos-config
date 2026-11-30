const SOURCE = path self ../plugins/shadow-actions/catalog.json

export def actions [] {
    open ($env.SHADOW_ACTION_CATALOG? | default $SOURCE)
    | get actions
    | each {|action| {terminal: false, confirm: false} | merge $action }
}
