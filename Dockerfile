FROM python:3.12-slim-bookworm

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    MCP_TRANSPORT=streamable-http

WORKDIR /app
COPY pyproject.toml README.md LICENSE plex_mcp_server.py watcher.py ./
COPY modules/ ./modules/
RUN pip install --no-cache-dir . \
    && useradd --create-home --uid 10001 plexmcp

USER plexmcp
EXPOSE 3001
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import socket; s=socket.create_connection(('localhost', 3001), timeout=3); s.close()"
ENTRYPOINT ["plex-mcp-server"]
CMD ["--host", "0.0.0.0", "--port", "3001"]
