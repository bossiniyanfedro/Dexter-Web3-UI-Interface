#!/bin/bash

PORT=${1:-8080}  # Default port 
echo "🚀 Flutter Web Port Forwarding"
echo "================================"
echo "Port yang digunakan: $PORT"
echo ""

ngrok_forward() {
    echo "ngrok..."
    echo "URL"
    ngrok http $PORT
}

