from flask import Flask, Response
from prometheus_client import (
    Counter,
    Gauge,
    Histogram,
    Summary,
    generate_latest,
    CONTENT_TYPE_LATEST
)
import random
import time

app = Flask(__name__)

# Define metrics
REQUEST_COUNT = Counter(
    'http_requests_total',
    'Total HTTP Requests',
    ['method', 'endpoint', 'status']
)

REQUEST_LATENCY = Histogram(
    'http_request_latency_seconds',
    'HTTP request latency in seconds',
    ['endpoint']
)

IN_PROGRESS = Gauge(
    'http_requests_in_progress',
    'Number of in progress HTTP requests',
    ['endpoint']
)

TEMPERATURE = Gauge(
    'system_temperature_celsius',
    'Current system temperature in Celsius'
)

DATA_SIZE = Summary(
    'data_processed_bytes',
    'Size of processed data in bytes'
)

@app.route('/')
def hello():
    # Track in-progress requests
    with IN_PROGRESS.labels(endpoint='/').track_inprogress():
        # Simulate some work
        time.sleep(random.uniform(0.1, 0.5))
        
        # Update request count
        REQUEST_COUNT.labels(method='GET', endpoint='/', status='200').inc()
        
        return "Hello World!"

@app.route('/data')
def data():
    with IN_PROGRESS.labels(endpoint='/data').track_inprogress():
        start_time = time.time()
        
        # Simulate data processing
        data_size = random.randint(100, 10000)
        DATA_SIZE.observe(data_size)
        
        # Simulate temperature reading
        TEMPERATURE.set(random.uniform(20.0, 30.0))
        
        # Record latency
        REQUEST_LATENCY.labels(endpoint='/data').observe(time.time() - start_time)
        REQUEST_COUNT.labels(method='GET', endpoint='/data', status='200').inc()
        
        return f"Processed {data_size} bytes of data"

@app.route('/metrics')
def metrics():
    return Response(
        generate_latest(),
        mimetype=CONTENT_TYPE_LATEST
    )

@app.route('/slow')
def slow():
    with IN_PROGRESS.labels(endpoint='/slow').track_inprogress():
        # Simulate a slow endpoint
        delay = random.uniform(1, 3)
        time.sleep(delay)
        
        REQUEST_LATENCY.labels(endpoint='/slow').observe(delay)
        REQUEST_COUNT.labels(method='GET', endpoint='/slow', status='200').inc()
        
        return f"Slow response after {delay:.2f} seconds"

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)