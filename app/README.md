# About

A simple python app that has some metrics exported in Prometheus format.


## Endpoints

`/` Hello World

`/slow` simulates a slow endpoint

`/data` simulates a time fetching some data

`/metrics` expose metrics


## Metrics Exported in `/metrics`
**Counter (REQUEST_COUNT):** Tracks total HTTP requests with labels for method, endpoint, and status

**Gauge (IN_PROGRESS):** Shows current in-progress requests

**Gauge (TEMPERATURE):** Demonstrates a system metric (simulated)

**Histogram (REQUEST_LATENCY):** Measures request latency distribution

**Summary (DATA_SIZE):** Tracks size of processed data

