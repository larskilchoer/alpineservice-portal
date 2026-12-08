
FROM python:3.13-slim

LABEL org.opencontainers.image.title="AlpineService API"
LABEL org.opencontainers.image.version="1.0.0"
LABEL org.opencontainers.image.authors="Loran"

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py .
RUN python -m py_compile app.py

RUN useradd --uid 10001 --no-create-home --shell /usr/sbin/nologin app

USER 10001

EXPOSE 8000

CMD ["python", "app.py"]
