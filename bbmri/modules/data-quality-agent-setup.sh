#!/bin/bash

if [ "$ENABLE_DATA_QUALITY_AGENT" == "true" ]; then
    log INFO "Data Quality Agent setup detected -- will start data-quality-agent service."
    if [ -z "${DATA_QUALITY_AGENT_ADMIN_PASSWORD}" ]; then
        : "${DATA_QUALITY_AGENT_ADMIN_PASSWORD:=$(generate_simple_password 'data quality agent admin')}"
        log INFO "Using generated Data Quality Agent admin password. Retrieve it after startup with: docker exec bridgehead-bbmri-data-quality-agent printenv APP_ADMIN_PASSWORD"
    fi
    export BRIDGEHEAD_UID="$(id -u bridgehead)"
    export BRIDGEHEAD_GID="$(id -g bridgehead)"
    export DATA_QUALITY_APP_BASE_PATH="/bbmri-data-quality-agent"
    OVERRIDE+=" -f ./$PROJECT/modules/data-quality-agent-compose.yml"
fi

