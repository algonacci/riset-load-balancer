FROM python:3.12-slim AS base

ARG BUILD_ENV=production
ENV APP_ENV=${BUILD_ENV} \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=on \
    PORT=8901

WORKDIR /app

# Install system dependencies
RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential curl \
    && rm -rf /var/lib/apt/lists/*

# Install uv (as root)
RUN pip install --no-cache-dir uv

# Create a non-root user with home directory
RUN groupadd -r riset-apps && useradd -r -g riset-apps -d /app riset-apps

# Set up UV virtual environment variables
ENV VIRTUAL_ENV=/opt/riset-load-balancer-venv \
    UV_PROJECT_ENVIRONMENT=/opt/riset-load-balancer-venv \
    PATH=/opt/riset-load-balancer-venv/bin:${PATH}

# Create venv directory and ownership
RUN mkdir -p $VIRTUAL_ENV \
    && chown -R riset-apps:riset-apps $VIRTUAL_ENV /app

# Switch to non-root user
USER riset-apps

# Copy dependency files with correct ownership
COPY --chown=riset-apps:riset-apps pyproject.toml uv.lock ./

# Install dependencies with UV
RUN uv sync --frozen --no-dev

# Copy application code with correct ownership
COPY --chown=riset-apps:riset-apps . .

# Create directories for static files
RUN mkdir -p /app/static/thumbnails

# Expose port
EXPOSE $PORT

# Health check
HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:$PORT/health || exit 1

# Use shell form for proper variable expansion
ENTRYPOINT ["/bin/sh", "-c"]
CMD ["gunicorn --bind 0.0.0.0:$PORT --workers 2 --worker-class sync --timeout 120 --keep-alive 5 app:app"]