@echo off
echo ========================================
echo Testing CloudPulse Server Connection
echo ========================================
echo.

echo Testing SSH connection...
ssh -o ConnectTimeout=5 -i "C:\Users\Saaz\Desktop\devops Projects\cloudpulse-terraform\cloudpulse-key" ubuntu@15.206.66.136 "echo 'SSH OK' && uptime"

echo.
echo Testing Frontend (port 3000)...
curl -m 5 http://15.206.66.136:3000

echo.
echo Testing Backend (port 8000)...
curl -m 5 http://15.206.66.136:8000

echo.
echo Testing Jenkins (port 8080)...
curl -m 5 http://15.206.66.136:8080

echo.
echo ========================================
echo If all tests fail, instance may be:
echo 1. Still rebooting (wait 2-3 min)
echo 2. Network blocked by ISP
echo 3. Needs manual investigation in AWS Console
echo ========================================
pause
