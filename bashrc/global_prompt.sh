#
# Matthew's global prompt colorization support file
#
# July 2011
#

# I used to use this. This is much easier to edit.
#  export PS1="\[\033]0;\u@\h: \w\007\]\[\033[1;32m\]\@ 
#    \[\033[0m\]\[\033[1;1m\]\[\033[1;31m\]\!\[\033[0m\] [\u@\h \W]\$ "

function matthew_prompt
{
    #
    # This function sets the prompt. Before calling this function,
    # the local bash profile script may set the following local 
    # environment variables to an ANSI color string.
    #
    #   PROMPT_HOSTCOLOR - color for hostname, uncolored by default
    #   PROMPT_USERCOLOR - color for username, by default, red if not matthew
    #

    local NOCOLOR="\[\033[0m\]"



    #
    # Terminal information for title bars
    #

    if [[ $TERM == xterm* || $OSTYPE == darwin* || $TERM == screen ]]
    then
        local TITLESTR="\[\033]0;\u@\h:\w\007\]"
    else
        local TITLESTR=""
    fi



    #
    # Prompt component additions - used for warnings, git status, etc.
    #

    # Username coloring for nonstandard user accounts
    if [ -z "$PROMPT_USERCOLOR" ]
    then
        local PROMPT_USERCOLOR=$NOCOLOR
        [[ "$USER" != "mwoitas" && "$USER" != "matthew" ]] && PROMPT_USERCOLOR="\[\033[1;31m\]"
    fi

    # Look at VIFs to determine if this system might be running Xen.
    vif_count=`/sbin/ifconfig 2>/dev/null | grep vif | awk -F. '{print $1}' | sort | uniq  | wc -l`
    if [[ "$vif_count" -gt "0" ]]
    then
        local WARNSTR=" [\[\033[4;41m\]XEN${NOCOLOR}]"
    else
        local WARNSTR=""
    fi
    
    
    # Add virtual environment if available
    # To do this, perform a function outcall looking for virtual environment
    # status; thematically copied from __git_ps1 implementation
    function __mmvv_virtualenv() {
        
        # Get the printf string if present
        local printf_format='(%s)';
        case "$#" in
        0 | 1)
            printf_format="${1:-$printf_format}"
            ;;
        esac
        
        # If virtualenv is defined here, emit the name for the prompt.
        # Add the formatting as defined in the function call and a prefix space
        if [ ! -z "$VIRTUAL_ENV" ]
        then
            vestring=$(basename "${VIRTUAL_ENV}")               # Base name
            vestring=$(printf -- "$printf_format" "$vestring")  # Add formatting
            printf -- " %s" "$vestring" # Prefix with unformatted space
        fi
    }
    # No surrounding spaces; they are added by the wrapper above
    # (we format with an underline, where that matters!)
    export VENVSTR="\$(__mmvv_virtualenv \"\[\033[04m\]%s${NOCOLOR}\")"

    # Add Azure CLI configuration if a non-default directory is selected
    function __mmvv_azure_config() {
        local azure_config_dir="${AZURE_CONFIG_DIR:-}"
        while [[ "$azure_config_dir" == */ && "$azure_config_dir" != / ]]; do
            azure_config_dir="${azure_config_dir%/}"
        done
        if [[ -z "$azure_config_dir" || "$azure_config_dir" == "${HOME%/}/.azure" ]]; then
            return
        fi

        local azure_config_name="${azure_config_dir##*/}"
        printf ' az:%s' "${azure_config_name:-/}"
    }
    # Dark magenta; defer the lookup so export/unset changes appear at the next prompt
    local AZURESTR="\[\033[0;35m\]\$(__mmvv_azure_config)${NOCOLOR}"


    # Add __git_ps1 if available
    type -t __git_ps1 > /dev/null
    if [[ "$?" -eq "0" ]]
    then
        # Note that we are including a dynamic evaluation via \$;
        # we are trusting that it is being sanitized for us.
        # Prefix with a space if not empty
        local GITSTR="\$(__git_ps1 \" \[\033[0;33m\]%s${NOCOLOR}\")"
    else
        local GITSTR=""
    fi



    #
    # Prompt construction
    #

    # Build the prompt components, wrapping prompt commands in colors
    local TIMESTR="\[\033[0;32m\]\@${NOCOLOR}"          # Light green time
    local HISTSTR="\[\033[0;90m\]\!${NOCOLOR}"          # Light grey history
    local USERSTR="${PROMPT_USERCOLOR}\u${NOCOLOR}"     # User color as determined above
    local HOSTSTR="${PROMPT_HOSTCOLOR}\h${NOCOLOR}"     # Host color from environment
    local DIRSTR="\W"

    # Create the general prompt, and set the command to choose between a
    # good (return = 0) and bad (return != nonzero) version.
    PROMPT_CONTENT="${TITLESTR}${TIMESTR} ${HISTSTR}${WARNSTR}${AZURESTR} [${USERSTR}@${HOSTSTR} ${DIRSTR}${VENVSTR}${GITSTR}]"
    PROMPT_GOOD="${PROMPT_CONTENT}\$ "
    PROMPT_BAD="${PROMPT_CONTENT}\[\033[0;31m\]\$${NOCOLOR} "
    export PROMPT_COMMAND='_RET=$?; history -a; [ $_RET = 0 ] && PS1=$PROMPT_GOOD || PS1=$PROMPT_BAD'

}

