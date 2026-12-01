# Builds the sleep_stress_ai submodule (services/sleep-stress-ai).
# Upstream main.py imports `routes.sleep_stress_router` and
# `services.sleep_stress_service`, but the repo keeps all files flat, so the
# image lays them out in the package folders main.py expects.
FROM python:3.12-slim
ENV PYTHONUNBUFFERED=1 PIP_NO_CACHE_DIR=1
WORKDIR /app
COPY services/sleep-stress-ai/requirements.txt .
RUN pip install -r requirements.txt
COPY services/sleep-stress-ai/main.py ./main.py
COPY services/sleep-stress-ai/sleep_stress_router.py ./routes/sleep_stress_router.py
COPY services/sleep-stress-ai/sleep_stress_service.py ./services/sleep_stress_service.py
RUN useradd -m app
USER app
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
