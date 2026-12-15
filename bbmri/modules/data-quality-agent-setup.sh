#!/bin/bash

ensure_data_quality_agent_password() {
    local config_file="/etc/bridgehead/${PROJECT}.local.conf"
    local previous_umask

    if [ -n "${DATA_QUALITY_AGENT_ADMIN_PASSWORD}" ]; then
        export DATA_QUALITY_AGENT_ADMIN_PASSWORD
        return
    fi

    if ! DATA_QUALITY_AGENT_ADMIN_PASSWORD="$(openssl rand -hex 24)" || [ -z "${DATA_QUALITY_AGENT_ADMIN_PASSWORD}" ]; then
        fail_and_report 1 "Unable to generate a password for the Data Quality Agent."
    fi

    # Keep a readable copy of the generated password in the local, non-versioned site configuration.
    # %q makes the generated assignment safe when this file is sourced as Bash by loadVars.
    if [ -e "${config_file}" ]; then
        chmod 600 "${config_file}" || fail_and_report 1 "Unable to secure ${config_file}."
    fi
    previous_umask="$(umask)"
    umask 077
    if ! printf '\n# Data Quality Agent administrator password\nDATA_QUALITY_AGENT_ADMIN_PASSWORD=%q\n' \
        "${DATA_QUALITY_AGENT_ADMIN_PASSWORD}" >> "${config_file}"; then
        umask "${previous_umask}"
        fail_and_report 1 "Unable to save the Data Quality Agent password in ${config_file}."
    fi
    umask "${previous_umask}"

    export DATA_QUALITY_AGENT_ADMIN_PASSWORD
}

if [ "$ENABLE_DATA_QUALITY_AGENT" == "true" ]; then
    log INFO "Data Quality Agent setup detected -- will start data-quality-agent service."
    if [ "${ACTION}" == "install" ] || [ "${ACTION}" == "start" ]; then
        ensure_data_quality_agent_password
    fi
    export BRIDGEHEAD_UID="$(id -u bridgehead)"
    export BRIDGEHEAD_GID="$(id -g bridgehead)"
    export DATA_QUALITY_APP_BASE_PATH="/bbmri-data-quality-agent"
    OVERRIDE+=" -f ./$PROJECT/modules/data-quality-agent-compose.yml"
fi

