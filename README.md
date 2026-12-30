# CloudPulse

A small three-service task app used to practise the path from a `git push` to a running deployment: Docker images, a Jenkins pipeline and Docker Compose on an AWS EC2 server.

You add a task in the browser, the API stores it and queues it, and a worker picks it up and marks it done.

```mermaid
graph LR
    B[Browser] --> N[nginx + HTML/JS :3000]
    N -->|/api| A[FastAPI :8000]
    A --> R[(Redis queue)]
    R --> W[Python worker]
    A --> D[(SQLite volume)]
    W --> D
```

| Service | Built with |
|---|---|
| Frontend | HTML and JavaScript served by nginx |
| Backend | FastAPI, SQLAlchemy, Prometheus metrics at `/metrics` |
| Worker | Python, Redis queue, Prometheus metrics on port 8001 |
| Storage | SQLite on a shared Docker volume |

## Run it

With Docker:

```bash
git clone https://github.com/MALIKABDULLAHAWAN/cloudpulse-app.git
cd cloudpulse-app
docker compose up --build
```

Open http://localhost:3000.

Without Docker or Redis, the backend uses an in-process queue:

```bash
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r backend/requirements.txt
uvicorn backend.main:app --port 8000
python proxy_server.py           # second terminal, serves the frontend on :3000
```

## Tests

```bash
pytest backend/
```

## Pipeline

[`jenkinsfile`](jenkinsfile) builds both images, tags them with the build number, pushes them to Docker Hub and redeploys with Docker Compose on the Jenkins host.

The server was provisioned with Terraform, which is not part of this repository. A Helm chart for Kubernetes is in [cloudpulse-manifests](https://github.com/MALIKABDULLAHAWAN/cloudpulse-manifests).

## Problems solved along the way

- **EC2 running out of memory during image builds:** a `t3.micro` has 1 GB of RAM, so 2 GB of swap was added at boot.
- **Tasks stuck on pending:** the backend and worker each had their own SQLite file. A shared volume fixed it.
- **Worker crashing on import:** running `python worker/worker.py` broke package imports. It now runs as `python -m worker.worker`.
- **EKS limits:** the sandbox account capped vCPUs, so the deployment moved to Docker Compose on a single EC2 instance.

## Author

Malik Abdullah Awan
