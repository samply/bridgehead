#!/bin/bash

if [[ "${ENABLE_QUERY_EXPLORER:-}" == "true" ]]; then
    log INFO "Query Explorer enabled."
    OVERRIDE+=" -f ./$PROJECT/modules/query-explorer-compose.yml"
fi
