# ==========================================
# Stage 1: Builder
# ==========================================
FROM python:3.14-slim AS builder

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

# Install production dependencies
COPY requirements.txt requirements-dev.txt ./

RUN python -m venv /opt/venv

RUN /opt/venv/bin/pip install \
    --no-cache-dir --no-compile -r requirements.txt

# Install testing dependencies separately
RUN pip install --no-cache-dir \
    -r requirements-dev.txt

# Copy application and test files
COPY src/ ./src/
COPY tests/ ./tests/

# Run automated tests
RUN python -m pytest tests/ -v

# Train and save the production model
RUN /opt/venv/bin/python -m src.train

# Remove unnecessary files from production environment
RUN find /opt/venv -type d -name tests \
    -prune -exec rm -rf {} + && \
    find /opt/venv -type d -name __pycache__ \
    -prune -exec rm -rf {} + && \
    find /opt/venv -type f -name "*.pyc" -delete && \
    /opt/venv/bin/python -m pip uninstall -y pip

# Verify optimised environment still works
RUN /opt/venv/bin/python src/predict.py


# ==========================================
# Stage 2: Runtime
# ==========================================
FROM python:3.14-slim AS runtime

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH"

# Copy optimised production dependencies
COPY --from=builder /opt/venv /opt/venv

# Copy application and trained model
COPY --from=builder /app/src ./src
COPY --from=builder /app/models ./models

# Create a non-root user
RUN groupadd --system appgroup && \
    useradd --system --gid appgroup appuser && \
    chown -R appuser:appgroup /app

USER appuser

# Verify model availability and inference
HEALTHCHECK --interval=30s --timeout=10s --start-period=10s --retries=3 \
    CMD ["python", "src/predict.py"]

# Default inference command
CMD ["python", "src/predict.py"]