# Snapshot file
# Unset all aliases to avoid conflicts with functions
# Functions
gawklibpath_append () 
{ 
    [ -z "$AWKLIBPATH" ] && AWKLIBPATH=`gawk 'BEGIN {print ENVIRON["AWKLIBPATH"]}'`;
    export AWKLIBPATH="$AWKLIBPATH:$*"
}
gawklibpath_default () 
{ 
    unset AWKLIBPATH;
    export AWKLIBPATH=`gawk 'BEGIN {print ENVIRON["AWKLIBPATH"]}'`
}
gawklibpath_prepend () 
{ 
    [ -z "$AWKLIBPATH" ] && AWKLIBPATH=`gawk 'BEGIN {print ENVIRON["AWKLIBPATH"]}'`;
    export AWKLIBPATH="$*:$AWKLIBPATH"
}
gawkpath_append () 
{ 
    [ -z "$AWKPATH" ] && AWKPATH=`gawk 'BEGIN {print ENVIRON["AWKPATH"]}'`;
    export AWKPATH="$AWKPATH:$*"
}
gawkpath_default () 
{ 
    unset AWKPATH;
    export AWKPATH=`gawk 'BEGIN {print ENVIRON["AWKPATH"]}'`
}
gawkpath_prepend () 
{ 
    [ -z "$AWKPATH" ] && AWKPATH=`gawk 'BEGIN {print ENVIRON["AWKPATH"]}'`;
    export AWKPATH="$*:$AWKPATH"
}

# setopts 3
set -o braceexpand
set -o hashall
set -o interactive-comments

# aliases 0

# exports 32
declare -x CODEX_HOME="/home/openclaw/.openclaw/agents/main/agent/codex-home"
declare -x CODEX_MANAGED_BY_NPM="1"
declare -x CODEX_MANAGED_PACKAGE_ROOT="/home/openclaw/.openclaw/npm/projects/openclaw-codex-8902d781d4/node_modules/@openclaw/codex/node_modules/@openai/codex"
declare -x DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/1000/bus"
declare -x GSM_SKIP_SSH_AGENT_WORKAROUND="true"
declare -x HOME="/home/openclaw"
declare -x INVOCATION_ID="003d50cff1ec42ab88cacaaa50bfc692"
declare -x JOURNAL_STREAM="9:3574"
declare -x LANG="C.UTF-8"
declare -x LOGNAME="openclaw"
declare -x MANAGERPID="332"
declare -x MEMORY_PRESSURE_WATCH="/sys/fs/cgroup/user.slice/user-1000.slice/user@1000.service/app.slice/openclaw-gateway.service/memory.pressure"
declare -x MEMORY_PRESSURE_WRITE="c29tZSAyMDAwMDAgMjAwMDAwMAA="
declare -x OPENCLAW_GATEWAY_PORT="18789"
declare -x OPENCLAW_GATEWAY_SERVICE_PID="1117"
declare -x OPENCLAW_PATH_BOOTSTRAPPED="1"
declare -x OPENCLAW_SERVICE_KIND="gateway"
declare -x OPENCLAW_SERVICE_MARKER="openclaw"
declare -x OPENCLAW_SERVICE_VERSION="2026.5.28"
declare -x OPENCLAW_SYSTEMD_UNIT="openclaw-gateway.service"
declare -x OPENCLAW_WINDOWS_TASK_NAME="OpenClaw Gateway"
declare -x OPENCLAW_WORKSPACE="/mnt/c/c/Users/ARJUN/.openclaw"
declare -x PATH="/home/openclaw/.openclaw/agents/main/agent/codex-home/tmp/arg0/codex-arg0mBVjJL:/home/openclaw/.openclaw/npm/projects/openclaw-codex-8902d781d4/node_modules/@openclaw/codex/node_modules/@openai/codex-linux-x64/vendor/x86_64-unknown-linux-musl/codex-path:/home/openclaw/.openclaw/tools/node-v22.22.0/bin:/usr/bin:/bin:/home/openclaw/.local/bin:/home/openclaw/.npm-global/bin:/home/openclaw/bin:/home/openclaw/.nix-profile/bin:/usr/local/bin:/snap/bin"
declare -x QT_ACCESSIBILITY="1"
declare -x SHELL="/bin/bash"
declare -x SHLVL="1"
declare -x SSH_AUTH_SOCK="/run/user/1000/gnupg/S.gpg-agent.ssh"
declare -x SYSTEMD_EXEC_PID="1117"
declare -x TMPDIR="/tmp"
declare -x USER="openclaw"
declare -x XDG_DATA_DIRS="/usr/local/share/:/usr/share/:/var/lib/snapd/desktop"
declare -x XDG_RUNTIME_DIR="/run/user/1000"
