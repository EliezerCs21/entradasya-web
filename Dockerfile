# Variante alpine + multi-stage + usuario no root
FROM python:3.12-alpine AS build
ENV PIP_NO_CACHE_DIR=1 PIP_DISABLE_PIP_VERSION_CHECK=1
WORKDIR /build
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
COPY requirements.txt .
RUN pip install -r requirements.txt

FROM python:3.12-alpine AS runtime
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PATH="/opt/venv/bin:$PATH" \
    SERVICE_NAME=web \
    HOST=0.0.0.0 \
    PORT=8000
RUN addgroup -S -g 10001 appuser \
 && adduser -S -D -H -u 10001 -G appuser appuser
WORKDIR /app
COPY --from=build /opt/venv /opt/venv
COPY --chown=appuser:appuser app ./app
COPY --chown=appuser:appuser static ./static
COPY --chown=appuser:appuser templates ./templates

USER appuser
EXPOSE 8000
CMD ["python", "-m", "app.main"]