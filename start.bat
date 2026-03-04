@echo off
REM VulnBookStore Quick Start Script for Windows
REM This script automates the setup and provides helpful information

echo ========================================================
echo          VulnBookStore - Setup Script (Windows)
echo    Vulnerable Web App with WAF for Security Testing
echo ========================================================
echo.

REM Check Docker
echo [*] Checking Docker installation...
docker --version >nul 2>&1
if errorlevel 1 (
    echo [!] Docker is not installed. Please install Docker Desktop first.
    pause
    exit /b 1
)
echo [+] Docker is installed

REM Check Docker Compose
echo [*] Checking Docker Compose installation...
docker-compose --version >nul 2>&1
if errorlevel 1 (
    echo [!] Docker Compose is not installed. Please install Docker Compose first.
    pause
    exit /b 1
)
echo [+] Docker Compose is installed

REM Stop existing containers
echo [*] Stopping existing containers...
docker-compose down 2>nul

REM Build and start
echo [*] Building and starting containers...
docker-compose up -d --build

REM Wait for services
echo [*] Waiting for services to be ready...
timeout /t 15 /nobreak >nul

REM Check status
echo [*] Checking container status...
docker-compose ps

echo.
echo ========================================================
echo              Services are ready!
echo ========================================================
echo.

echo Web Application (with WAF Protection):
echo   http://localhost:8080
echo   This is the PROTECTED version with ModSecurity WAF
echo.

echo Web Application (Direct Access - No WAF):
echo   http://localhost:5000
echo   This is the VULNERABLE version without protection
echo.

echo phpMyAdmin (Database Management):
echo   http://localhost:9000
echo   Username: root
echo   Password: rootpassword
echo.

echo Default Login Credentials:
echo   Admin: admin / admin123
echo   User:  user / user123
echo   Test:  testuser / password
echo.

echo ========================================================
echo                 Quick Commands
echo ========================================================
echo.

echo View logs:
echo   docker-compose logs -f
echo   docker-compose logs -f web
echo   docker-compose logs -f waf
echo.

echo Stop containers:
echo   docker-compose down
echo.

echo Restart containers:
echo   docker-compose restart
echo.

echo ========================================================
echo                  Documentation
echo ========================================================
echo.

echo Available documentation:
echo   README.md            - Project overview
echo   QUICKSTART.md        - Quick start guide
echo   INSTALLATION.md      - Full installation guide
echo   VULNERABILITIES.md   - List of vulnerabilities
echo   TESTING.md           - Testing procedures
echo   PAYLOADS.md          - Attack payloads
echo.

echo ========================================================
echo                    WARNING
echo ========================================================
echo.
echo This application contains INTENTIONAL security vulnerabilities!
echo Only use in isolated lab environments for:
echo   - Security training and education
echo   - Penetration testing practice
echo   - WAF/IDS/IPS testing
echo   - Security research
echo.
echo NEVER deploy to production or expose to the internet!
echo.

echo Setup complete! Happy testing!
echo.
pause
