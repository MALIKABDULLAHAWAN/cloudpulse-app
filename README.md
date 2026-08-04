# ☁️ CloudPulse — DevOps Capstone Project

![Status](https://img.shields.io/badge/Status-Completed-success?style=for-the-badge)
![AWS](https://img.shields.io/badge/AWS-EC2%20%7C%20VPC-FF9900?style=for-the-badge&logo=amazonaws)
![Terraform](https://img.shields.io/badge/Terraform-Infrastructure_as_Code-7B42BC?style=for-the-badge&logo=terraform)
![Jenkins](https://img.shields.io/badge/Jenkins-CI%2FCD_Pipeline-D24939?style=for-the-badge&logo=jenkins)
![Docker](https://img.shields.io/badge/Docker-Containerization-2496ED?style=for-the-badge&logo=docker)

**A full-stack cloud monitoring web application built with a complete, automated DevOps pipeline.**

> **Author:** Malik Abdullah Awan | **AWS Region:** `ap-south-1` (Mumbai) | **Live Server:** `http://13.126.38.242:3000`

---

## 📋 Table of Contents
- [What is CloudPulse?](#what-is-cloudpulse)
- [Architecture Overview](#architecture-overview)
- [Tech Stack & Why We Chose It](#tech-stack--why-we-chose-it)
- [The CI/CD Pipeline Workflow](#the-cicd-pipeline-workflow)
- [Key Engineering Challenges Solved](#key-engineering-challenges-solved)
- [Directory Structure](#directory-structure)

---

## What is CloudPulse?

CloudPulse is a real-time cloud resource monitoring web application. It is built as a distributed microservices architecture consisting of:

| Service | Language | Role |  
|---|---|---|
| **Frontend** | HTML/JS | Browser UI that displays cloud metrics |
| **Backend** | Python (FastAPI) | REST API that serves data to the frontend |
| **Worker** | Python | Background process that pulls tasks from a Redis queue |
| **Database** | SQLite | Shared volume database storing task status |
| **Cache/Queue**| Redis | Message broker for background tasks |

The goal of this project is not just the application itself — it is to build a **fully automated DevOps pipeline** around it that mirrors real-world production engineering.

---

## Architecture Overview

```mermaid
graph TD
    A[Developer Pushes Code] -->|GitHub Webhook| B(Jenkins CI/CD)
    B -->|Builds & Pushes| C[Docker Hub Registry]
    B -->|SSH Deploy| D[AWS EC2 Instance]
    
    subgraph AWS EC2 [Live Environment - AWS EC2]
        E(Docker Compose)
        E --> F[React Frontend:3000]
        E --> G[FastAPI Backend:8000]
        E --> H[Python Worker]
        E --> I[(Redis Cache)]
        E --> J[(Shared SQLite Volume)]
        
        F --> G
        G --> I
        H --> I
        G --> J
        H --> J
    end
```

---

## Tech Stack & Why We Chose It

### 1. 🐳 Docker & Docker Compose — Container Orchestration
- **What it does:** Wraps the app and all its dependencies into portable container images and orchestrates them.
- **Why we need it:** Guarantees the app runs identically on any machine. `docker-compose` ensures the frontend, backend, worker, and Redis containers start together on the same network with shared data volumes.

### 2. 🔧 Jenkins — Continuous Integration & Deployment (CI/CD)
- **What it does:** Watches GitHub for new code commits. When a developer pushes code, Jenkins automatically builds the Docker images, pushes them to Docker Hub, and deploys the new version without human involvement.
- **Why we need it:** Automates the software delivery process, reducing deployment time from 30 manual minutes to 0 minutes of human effort.

### 3. 🏗️ Terraform — Infrastructure as Code (IaC)
- **What it does:** Defines the entire cloud infrastructure as code. Terraform automatically provisions the VPC, Subnets, Security Groups, Internet Gateways, and the EC2 server.
- **Why we need it:** Ensures the server setup is version-controlled, repeatable, and documented. 

### 4. 📜 Shell Scripting — Configuration Management
- **What it does:** The `jenkins-init.sh` script is injected into the EC2 User Data by Terraform. It automatically installs Java 21, Jenkins, Docker, and Docker Compose on boot.
- **Why we need it:** Configuration Management means the software setup of the server is automated. If a server dies, Terraform creates a new one, and the script self-configures it completely.

---

## The CI/CD Pipeline Workflow

The pipeline is defined in the `jenkinsfile` and executes the following stages automatically on every `git push`:

1. **Checkout SCM:** Pulls the latest code from GitHub.
2. **Build Python Image:** Builds the Docker image for the Backend and Worker services.
3. **Build Frontend Image:** Builds the Docker image for the web UI.
4. **Push Images to Registry:** Pushes the built images to Docker Hub so they can be pulled from anywhere.
5. **Deploy locally with Docker Compose:** Runs `docker-compose up -d` on the EC2 server to pull the new images, recreate the containers, and bring the new version live with zero downtime.

---

## Key Engineering Challenges Solved

Building this pipeline wasn't without hurdles. Here are the major challenges diagnosed and resolved during development:

### 1. EKS vCPU Sandbox Limits
- **Issue:** Initially attempted to deploy on Amazon EKS (Kubernetes), but the AWS Sandbox account enforced a strict limit of 8 vCPUs.
- **Fix:** Pivoted to a single-node architecture using Docker Compose on EC2, which perfectly fits within the free-tier constraints while still demonstrating microservice orchestration.

### 2. EC2 Memory Thrashing & Hangs
- **Issue:** The `t3.micro` EC2 instance only has 1GB of physical RAM. When Jenkins ran `docker build`, the kernel would run completely out of memory, causing the server to freeze and become "impaired" in AWS.
- **Fix:** Updated the Terraform User Data script to automatically provision **2 GB of Swap Memory** (`/swapfile`). This allows the server to offload inactive memory to disk, keeping builds fast and preventing crashes.

### 3. Shared Database State in Microservices
- **Issue:** The Backend and Worker containers were both writing to their own separate, isolated local SQLite databases. Tasks would stay "PENDING" on the frontend because the backend couldn't see the worker's updates.
- **Fix:** Implemented a **Docker Shared Volume** (`db_data`) mapped to `/app/data` in both containers, ensuring they read and write to the exact same database file.

### 4. Python Package Module Imports
- **Issue:** The worker container was crashing with `ModuleNotFoundError` because it was running as `python worker/worker.py`, breaking absolute imports like `from worker.database import ...`.
- **Fix:** Changed the Docker Compose command to `python -m worker.worker` with a working directory of `/app`, instructing Python to treat the directory as a proper package.

---

## Directory Structure

```text
devops Projects/
│
├── Project 1/                    ← The CloudPulse Application
│   ├── frontend/                 ← Frontend React/JS code
│   ├── backend/                  ← FastAPI backend API
│   ├── worker/                   ← Celery/Redis Python worker
│   ├── Dockerfile.frontend       ← Docker build for frontend
│   ├── Dockerfile.python         ← Docker build for backend/worker
│   ├── jenkinsfile               ← The Jenkins CI/CD pipeline definition
│   ├── docker-compose.yml        ← Orchestrates all containers & volumes
│   └── README.md                 ← 📖 This file
│
├── cloudpulse-terraform/         ← Infrastructure as Code
│   ├── main.tf                   ← Provisions EC2, VPC, Security Groups
│   └── jenkins-init.sh           ← Auto-configures Java, Jenkins, Docker, and Swap
```
