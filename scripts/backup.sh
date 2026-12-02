#!/bin/bash
TIMESTAMP=$(date +%Y-%m-%d_%H%M)
BACKUP_FILE="$HOME/webapp-project/backups/site_backup_$TIMESTAMP.tar.gz"

tar -czf "$BACKUP_FILE" -C "$HOME/webapp-project" config logs
echo "Backup created successfully at: $BACKUP_FILE"
