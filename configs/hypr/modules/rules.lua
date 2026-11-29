--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/configuring/core/rules/
hl.layer_rule({
    name = "instant-hyprlauncher",
    match = { namespace = "^hyprlauncher$" },
    no_anim = true,
})

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})


hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- App routing rules
hl.window_rule({
    name  = "brave-workspace",
    match = { class = "(?i)^brave-browser$" },

    workspace = "2",
})

hl.window_rule({
    name  = "code-workspace",
    match = { class = "(?i)^(code|com[.]microsoft[.]vscode)$" },

    workspace = "3",
})

hl.window_rule({
    name  = "spotify-workspace",
    match = { class = "(?i)^spotify$" },

    workspace = "10",
})
