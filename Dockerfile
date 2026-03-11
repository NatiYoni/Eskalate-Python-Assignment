FROM python:3.12.4-slim

WORKDIR /app
COPY requirements.txt .
RUN apt-get update && apt-get upgrade -y && pip install --no-cache-dir -r requirements.txt
COPY . .
CMD [ "python", "-m", "pytest", "-v"]