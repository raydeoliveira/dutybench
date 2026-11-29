FROM python:3.12-slim

WORKDIR /app

COPY dutybench.py dutybench_core.py dutybench_import.py dutybench_mcp.py /app/
COPY examples /app/examples

USER nobody

ENTRYPOINT ["python3", "-B", "/app/dutybench.py", "mcp"]
