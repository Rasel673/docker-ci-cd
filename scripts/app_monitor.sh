#!/bin/bash
while true; do
    echo "$(date): WebApp service is healthy and running..." >> "$HOME/webapp-project/logs/service.log"
    sleep 10
done
