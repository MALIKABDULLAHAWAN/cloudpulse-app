#!/bin/bash
# SSH into Jenkins server and check container status

echo "=== Checking Container Status ==="
docker ps -a

echo ""
echo "=== Frontend Container Logs ==="
docker logs cloudpulse_frontend_1 --tail 20

echo ""
echo "=== Backend Container Logs ==="
docker logs cloudpulse_backend_1 --tail 20

echo ""
echo "=== Worker Container Logs ==="
docker logs cloudpulse_worker_1 --tail 20

echo ""
echo "=== Testing Application ==="
echo "Frontend (port 3000):"
curl -I http://localhost:3000

echo ""
echo "Backend (port 8000):"
curl -I http://localhost:8000/docs

echo ""
echo "=== Container Network ==="
docker network inspect cloudpulse_default | grep -A 5 "Containers"
