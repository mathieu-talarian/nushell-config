# pnpm
# pnpm's default home per OS: ~/Library/pnpm on macOS,
# $XDG_DATA_HOME/pnpm (~/.local/share/pnpm) on Linux, %LOCALAPPDATA%\pnpm on
# Windows (where its shims sit directly in PNPM_HOME, not in a bin/ subdir).
$env.PNPM_HOME = $env.PNPM_HOME? | default (match $nu.os-info.name {
    "macos" => ($nu.home-dir | path join "Library" "pnpm")
    "windows" => ($env.LOCALAPPDATA | path join "pnpm")
    _ => ($env.XDG_DATA_HOME? | default ($nu.home-dir | path join ".local" "share") | path join "pnpm")
})
let pnpm_bin = if $nu.os-info.name == "windows" { $env.PNPM_HOME } else { $env.PNPM_HOME | path join "bin" }
$env.PATH = ($env.PATH | split row (char esep) | prepend $pnpm_bin)
# pnpm end
