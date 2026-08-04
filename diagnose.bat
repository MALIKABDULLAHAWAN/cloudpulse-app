@echo off
echo ========================================
echo CloudPulse Diagnostics
echo ========================================
echo.

ssh -i "C:\Users\Saaz\Desktop\devops Projects\cloudpulse-terraform\cloudpulse-key" ubuntu@15.206.66.136 "cd /var/lib/jenkins/workspace/CloudPulse && docker ps -a && echo. && echo === Backend Logs === && docker logs cloudpulse_backend_1 --tail 30 && echo. && echo === Frontend Logs === && docker logs cloudpulse_frontend_1 --tail 20 && echo. && echo === Worker Logs === && docker logs cloudpulse_worker_1 --tail 20 && echo. && echo === Test Backend Directly === && curl -I http://localhost:8000/docs"

pause
