#!/bin/sh

# Default values
SIGNALDECK_MODE=${SIGNALDECK_MODE:-prod}
SIGNALDECK_DEBUG=${SIGNALDECK_DEBUG:-false}
SIGNALDECK_DEBUG_PORT=${SIGNALDECK_DEBUG_PORT:-5678}

if [ "$SIGNALDECK_MODE" = "dev" ]; then
    echo "Starting SignalDeck in DEV mode..."

    if [ "$SIGNALDECK_DEBUG" = "true" ]; then
        echo "Debug mode enabled (debugpy on port $SIGNALDECK_DEBUG_PORT)..."

        exec python -Xfrozen_modules=off -m debugpy \
            --listen 0.0.0.0:5555 \
            --wait-for-client \
            /usr/local/bin/signaldeck run \
            --config "$SIGNALDECK_CONFIG" \
            --templates "$SIGNALDECK_TEMPLATES"
    else
        exec signaldeck run \
            --config "$SIGNALDECK_CONFIG" \
            --templates "$SIGNALDECK_TEMPLATES"
    fi

else
    echo "Starting SignalDeck in PROD mode (Gunicorn)..."

    exec gunicorn \
        "signaldeck_core.app_factory:create_app_from_env()" \
        --bind 0.0.0.0:5000 \
        --workers 1 \
        --threads 4
fi