# Builds the sleep_stress_ai submodule (services/sleep-stress-ai).
#
# The submodule has imported these modules both ways across revisions:
#   from routes.sleep_stress_router import ...   and   from sleep_stress_router import ...
#   from services.sleep_stress_service import ... and   from sleep_stress_service import ...
# The files themselves are flat in the repo, so lay each module out twice:
# next to main.py (flat) and inside routes/ and services/ (package). Then
# whichever import the checked-out revision uses resolves.
FROM python:3.12-slim
ENV PYTHONUNBUFFERED=1 PIP_NO_CACHE_DIR=1
WORKDIR /app
COPY services/sleep-stress-ai/requirements.txt .
RUN pip install -r requirements.txt
COPY services/sleep-stress-ai/main.py ./main.py
COPY services/sleep-stress-ai/sleep_stress_router.py ./sleep_stress_router.py
COPY services/sleep-stress-ai/sleep_stress_router.py ./routes/sleep_stress_router.py
COPY services/sleep-stress-ai/sleep_stress_service.py ./sleep_stress_service.py
COPY services/sleep-stress-ai/sleep_stress_service.py ./services/sleep_stress_service.py
RUN touch routes/__init__.py services/__init__.py
RUN useradd -m app
USER app
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
