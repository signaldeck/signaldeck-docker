FROM python:3.13-slim AS base

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir --upgrade pip

# Will be provided by GitHub Actions, e.g. 0.3.0 or main
ARG SIGNALDECK_VERSION=main

# Core stack
RUN pip install --no-cache-dir \
    "git+https://github.com/signaldeck/signaldeck-core.git@${SIGNALDECK_VERSION}" \
    "git+https://github.com/signaldeck/signaldeck-sdk.git@${SIGNALDECK_VERSION}" \
    "git+https://github.com/signaldeck/signaldeck-ui.git@${SIGNALDECK_VERSION}" \
    gunicorn \
    debugpy

ENV PYTHONPATH=/plugins

COPY docker/docker-entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 5000 5555
ENTRYPOINT ["/entrypoint.sh"]

# -------------------------------
# signaldeck
# -------------------------------
FROM base AS signaldeck

ARG SIGNALDECK_VERSION=main

RUN pip install --no-cache-dir \
    "git+https://github.com/signaldeck/signaldeck-plugin-main.git@${SIGNALDECK_VERSION}"

# -------------------------------
# signaldeck-energy
# -------------------------------
FROM signaldeck AS signaldeck-energy

ARG SIGNALDECK_VERSION=main

RUN pip install --no-cache-dir \
    "git+https://github.com/signaldeck/signaldeck-plugin-energy.git@${SIGNALDECK_VERSION}"