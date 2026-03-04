FROM nginx:alpine

# Install ModSecurity and dependencies
RUN apk add --no-cache \
    libmodsecurity3 \
    libmodsecurity3-dev \
    nginx-mod-http-modsecurity \
    git \
    wget \
    && rm -rf /var/cache/apk/*

# Create directories
RUN mkdir -p /etc/nginx/modsecurity /var/log/modsecurity

# Copy ModSecurity configuration
COPY modsecurity/modsecurity.conf /etc/nginx/modsecurity/
COPY modsecurity/rules /etc/nginx/modsecurity/rules/

# Download OWASP Core Rule Set
RUN cd /etc/nginx/modsecurity && \
    git clone https://github.com/coreruleset/coreruleset.git && \
    cd coreruleset && \
    mv crs-setup.conf.example crs-setup.conf

# Copy Nginx configuration
COPY nginx.conf /etc/nginx/nginx.conf

# Expose ports
EXPOSE 80 443

CMD ["nginx", "-g", "daemon off;"]
