#!/bin/bash

# VulnBookStore Quick Start Script
# This script automates the setup and provides helpful information

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Banner
echo -e "${BLUE}"
echo "╔══════════════════════════════════════════════════════╗"
echo "║         VulnBookStore - Setup Script                ║"
echo "║    Vulnerable Web App with WAF for Security Testing ║"
echo "╚══════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Check if Docker is installed
echo -e "${YELLOW}[*] Checking Docker installation...${NC}"
if ! command -v docker &> /dev/null; then
    echo -e "${RED}[!] Docker is not installed. Please install Docker first.${NC}"
    exit 1
fi
echo -e "${GREEN}[✓] Docker is installed${NC}"

# Check if Docker Compose is installed
echo -e "${YELLOW}[*] Checking Docker Compose installation...${NC}"
if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}[!] Docker Compose is not installed. Please install Docker Compose first.${NC}"
    exit 1
fi
echo -e "${GREEN}[✓] Docker Compose is installed${NC}"

# Check if running as root or with docker permissions
echo -e "${YELLOW}[*] Checking Docker permissions...${NC}"
if ! docker ps &> /dev/null; then
    echo -e "${RED}[!] Cannot run docker commands. Please run with sudo or add user to docker group${NC}"
    exit 1
fi
echo -e "${GREEN}[✓] Docker permissions OK${NC}"

# Stop existing containers if any
echo -e "${YELLOW}[*] Stopping existing containers...${NC}"
docker-compose down 2>/dev/null || true

# Build and start containers
echo -e "${YELLOW}[*] Building and starting containers...${NC}"
docker-compose up -d --build

# Wait for services to be ready
echo -e "${YELLOW}[*] Waiting for services to be ready...${NC}"
sleep 10

# Check if containers are running
echo -e "${YELLOW}[*] Checking container status...${NC}"
if docker-compose ps | grep -q "Up"; then
    echo -e "${GREEN}[✓] Containers are running${NC}"
else
    echo -e "${RED}[!] Some containers failed to start. Check logs with: docker-compose logs${NC}"
    exit 1
fi

# Display service URLs
echo -e "\n${GREEN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              Services are ready!                     ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════╝${NC}\n"

echo -e "${BLUE}Web Application (with WAF Protection):${NC}"
echo -e "  ${GREEN}http://localhost:8080${NC}"
echo -e "  This is the PROTECTED version with ModSecurity WAF\n"

echo -e "${BLUE}Web Application (Direct Access - No WAF):${NC}"
echo -e "  ${GREEN}http://localhost:5000${NC}"
echo -e "  This is the VULNERABLE version without protection\n"

echo -e "${BLUE}phpMyAdmin (Database Management):${NC}"
echo -e "  ${GREEN}http://localhost:9000${NC}"
echo -e "  Username: ${YELLOW}root${NC}"
echo -e "  Password: ${YELLOW}rootpassword${NC}\n"

echo -e "${BLUE}Default Login Credentials:${NC}"
echo -e "  Admin: ${YELLOW}admin${NC} / ${YELLOW}admin123${NC}"
echo -e "  User:  ${YELLOW}user${NC} / ${YELLOW}user123${NC}"
echo -e "  Test:  ${YELLOW}testuser${NC} / ${YELLOW}password${NC}\n"

# Quick tests
echo -e "${YELLOW}[*] Running quick tests...${NC}\n"

# Test WAF status
echo -e "${BLUE}Testing WAF Status:${NC}"
WAF_STATUS=$(curl -s http://localhost:8080/waf-status | head -n 1)
if [ ! -z "$WAF_STATUS" ]; then
    echo -e "${GREEN}[✓] WAF is active: $WAF_STATUS${NC}\n"
else
    echo -e "${RED}[!] WAF might not be working properly${NC}\n"
fi

# Test SQL Injection blocking
echo -e "${BLUE}Testing SQL Injection Protection:${NC}"
SQLI_TEST=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:8080/search?q=' OR '1'='1")
if [ "$SQLI_TEST" -eq 403 ]; then
    echo -e "${GREEN}[✓] WAF successfully blocked SQL Injection attempt${NC}\n"
else
    echo -e "${YELLOW}[!] SQL Injection not blocked (Status: $SQLI_TEST)${NC}\n"
fi

# Test direct access (should be vulnerable)
echo -e "${BLUE}Testing Direct Access (should be vulnerable):${NC}"
DIRECT_TEST=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:5000/search?q=' OR '1'='1")
if [ "$DIRECT_TEST" -eq 200 ]; then
    echo -e "${GREEN}[✓] Direct access is vulnerable (as expected)${NC}\n"
else
    echo -e "${YELLOW}[!] Unexpected response from direct access (Status: $DIRECT_TEST)${NC}\n"
fi

# Usage instructions
echo -e "${GREEN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                 Quick Commands                       ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════╝${NC}\n"

echo -e "${BLUE}View logs:${NC}"
echo -e "  docker-compose logs -f"
echo -e "  docker-compose logs -f web"
echo -e "  docker-compose logs -f waf\n"

echo -e "${BLUE}Stop containers:${NC}"
echo -e "  docker-compose down\n"

echo -e "${BLUE}Restart containers:${NC}"
echo -e "  docker-compose restart\n"

echo -e "${BLUE}View WAF protection logs:${NC}"
echo -e "  docker-compose exec waf tail -f /var/log/modsecurity/audit.log\n"

echo -e "${BLUE}Access database shell:${NC}"
echo -e "  docker-compose exec db mysql -u bookuser -pbookpass123 bookstore\n"

# Documentation
echo -e "${GREEN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                  Documentation                       ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════╝${NC}\n"

echo -e "${BLUE}Available documentation:${NC}"
echo -e "  ${YELLOW}README.md${NC}            - Project overview"
echo -e "  ${YELLOW}QUICKSTART.md${NC}        - This guide in detail"
echo -e "  ${YELLOW}INSTALLATION.md${NC}      - Full installation guide"
echo -e "  ${YELLOW}VULNERABILITIES.md${NC}   - List of vulnerabilities"
echo -e "  ${YELLOW}TESTING.md${NC}           - Testing procedures"
echo -e "  ${YELLOW}PAYLOADS.md${NC}          - Attack payloads\n"

# Warning
echo -e "${RED}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${RED}║                    ⚠️  WARNING  ⚠️                    ║${NC}"
echo -e "${RED}╚══════════════════════════════════════════════════════╝${NC}\n"
echo -e "${RED}This application contains INTENTIONAL security vulnerabilities!${NC}"
echo -e "${RED}Only use in isolated lab environments for:${NC}"
echo -e "${RED}  • Security training and education${NC}"
echo -e "${RED}  • Penetration testing practice${NC}"
echo -e "${RED}  • WAF/IDS/IPS testing${NC}"
echo -e "${RED}  • Security research${NC}\n"
echo -e "${RED}NEVER deploy to production or expose to the internet!${NC}\n"

echo -e "${GREEN}Setup complete! Happy testing! 🎓🔒${NC}\n"
