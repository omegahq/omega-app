# Builds the OMEGA-AI submodule (services/omega-ai) into a FastAPI image.
# The submodule has no Dockerfile of its own and is not modified.
FROM python:3.12-slim
ENV PYTHONUNBUFFERED=1 PIP_NO_CACHE_DIR=1
WORKDIR /app
COPY services/omega-ai/requirements.txt .
RUN pip install -r requirements.txt
COPY services/omega-ai/api.py services/omega-ai/omega_ai.py ./
RUN useradd -m app
USER app
EXPOSE 8000
CMD ["uvicorn", "api:app", "--host", "0.0.0.0", "--port", "8000"]
