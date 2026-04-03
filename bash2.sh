#!/bin/bash

PROJECT="devops-pro"

echo "íº€ Creating advanced DevOps project structure..."

# Root folders
mkdir -p $PROJECT/{services,api-gateway,k8s/{deployments,services,ingress},docker,monitoring/grafana,.github/workflows,terraform}

# Microservices
for service in user-service product-service order-service
do
  mkdir -p $PROJECT/services/$service

  # app file
  cat <<EOL > $PROJECT/services/$service/app.js
const express = require('express');
const app = express();

app.get('/', (req, res) => {
  res.send('${service} is running íº€');
});

app.listen(3000, () => console.log('${service} running on port 3000'));
EOL

  # package.json
  cat <<EOL > $PROJECT/services/$service/package.json
{
  "name": "$service",
  "version": "1.0.0",
  "main": "app.js",
  "dependencies": {
    "express": "^4.18.2"
  }
}
EOL

  # Dockerfile
  cat <<EOL > $PROJECT/services/$service/Dockerfile
FROM node:18
WORKDIR /app
COPY . .
RUN npm install
EXPOSE 3000
CMD ["node", "app.js"]
EOL

done

# API Gateway (Nginx)
cat <<EOL > $PROJECT/api-gateway/nginx.conf
events {}

http {
  server {
    listen 80;

    location /users {
      proxy_pass http://user-service:3000;
    }

    location /products {
      proxy_pass http://product-service:3000;
    }

    location /orders {
      proxy_pass http://order-service:3000;
    }
  }
}
EOL

# Kubernetes Deployment example
cat <<EOL > $PROJECT/k8s/deployments/user-deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: user-service
spec:
  replicas: 2
  selector:
    matchLabels:
      app: user-service
  template:
    metadata:
      labels:
        app: user-service
    spec:
      containers:
      - name: user-service
        image: user-service:latest
        ports:
        - containerPort: 3000
EOL

# Kubernetes Service
cat <<EOL > $PROJECT/k8s/services/user-service.yaml
apiVersion: v1
kind: Service
metadata:
  name: user-service
spec:
  selector:
    app: user-service
  ports:
    - port: 80
      targetPort: 3000
EOL

# Ingress
cat <<EOL > $PROJECT/k8s/ingress/ingress.yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: devops-ingress
spec:
  rules:
    - http:
        paths:
          - path: /users
            pathType: Prefix
            backend:
              service:
                name: user-service
                port:
                  number: 80
EOL

# Prometheus config
cat <<EOL > $PROJECT/monitoring/prometheus.yml
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'node-app'
    static_configs:
      - targets: ['user-service:3000']
EOL

# CI Pipeline
cat <<EOL > $PROJECT/.github/workflows/ci.yml
name: CI

on:
  push:
    branches: [ "main" ]

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v3

      - name: Build Docker images
        run: |
          docker build -t user-service ./services/user-service
          docker build -t product-service ./services/product-service
          docker build -t order-service ./services/order-service
EOL

# CD Pipeline
cat <<EOL > $PROJECT/.github/workflows/cd.yml
name: CD

on:
  push:
    branches: [ "main" ]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Deploy (placeholder)
        run: echo "Deploy to Kubernetes here"
EOL

# README
cat <<EOL > $PROJECT/README.md
# DevOps Pro Project íº€

## Features
- Microservices (Node.js)
- Dockerized apps
- Kubernetes deployment
- CI/CD pipelines
- Monitoring with Prometheus

## Run
docker build -t user-service ./services/user-service
EOL

echo "âœ… Project '$PROJECT' created successfully!"
