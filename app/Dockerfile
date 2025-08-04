FROM python:3.13-slim
RUN groupadd app --gid 33000 \
  && useradd app --uid 33000 --gid 33000 
WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt
COPY main.py .
USER app
EXPOSE 5000
CMD ["python", "main.py"]