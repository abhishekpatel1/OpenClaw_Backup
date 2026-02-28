#!/bin/bash

# --- Configuration ---
BACKUP_ROOT="/data/.openclaw/backups/OpenClaw_Backup"
GITHUB_REPO_URL="https://github.com/abhishekpatel1/OpenClaw_Backup.git"
WORKSPACE_DIR="/data/.openclaw/workspace"
DATE_TAG=$(date +"%Y-%m-%d-%H%M%S")
COMMIT_MESSAGE="OpenClaw backup: ${DATE_TAG}"
LOG_FILE="/data/.openclaw/workspace/logs/openclaw_backup.log"

# Create log directory if not exists
mkdir -p "$(dirname "$LOG_FILE")"

exec >> "$LOG_FILE" 2>&1

echo "[$(date)] Starting OpenClaw backup..."

# Ensure git is installed
if ! command -v git &> /dev/null; then
    echo "ERROR: git is not installed."
    exit 1
fi

# Ensure backup directory exists
if [ ! -d "$BACKUP_ROOT" ]; then
    echo "[$(date)] Cloning repository..."
    git clone "$GITHUB_REPO_URL" "$BACKUP_ROOT" || {
        echo "ERROR: Failed to clone repository."
        exit 1
    }
fi

cd "$BACKUP_ROOT" || { echo "ERROR: Failed to change directory to backup root."; exit 1; }

# Configure git user if not set
if [ -z "$(git config user.email)" ]; then
    git config user.email "openclaw-backup@local"
    git config user.name "OpenClaw Backup Bot"
fi

# Check for credentials
# We expect credentials to be handled by git-credential-store or similar.
# If pushing fails, we will notify (log error).

# Copy critical files using cp (rsync might be missing)
echo "[$(date)] Copying critical files..."

# Ensure backup directory exists
mkdir -p "$BACKUP_ROOT/workspace"

# Clean previous backup files to ensure deletions propagate (preserving .git)
# find "$BACKUP_ROOT" -mindepth 1 -maxdepth 1 -not -name '.git' -exec rm -rf {} +
# But wait, .git is at root of BACKUP_ROOT? Yes.
# So we can remove everything except .git
find "$BACKUP_ROOT" -mindepth 1 -maxdepth 1 -not -name '.git' -exec rm -rf {} +

# Re-create structure
mkdir -p "$BACKUP_ROOT"

# Copy specific files and directories
cp -r "$WORKSPACE_DIR/memory" "$BACKUP_ROOT/" 2>/dev/null || true
cp -r "$WORKSPACE_DIR/skills" "$BACKUP_ROOT/" 2>/dev/null || true
cp "$WORKSPACE_DIR/SOUL.md" "$BACKUP_ROOT/" 2>/dev/null || true
cp "$WORKSPACE_DIR/BOOTSTRAP.md" "$BACKUP_ROOT/" 2>/dev/null || true
cp "$WORKSPACE_DIR/AGENTS.md" "$BACKUP_ROOT/" 2>/dev/null || true
cp "$WORKSPACE_DIR/JOB_HUNTER.md" "$BACKUP_ROOT/" 2>/dev/null || true
cp "$WORKSPACE_DIR/DUTCH_TUTOR.md" "$BACKUP_ROOT/" 2>/dev/null || true
cp "$WORKSPACE_DIR/IDENTITY.md" "$BACKUP_ROOT/" 2>/dev/null || true
cp "$WORKSPACE_DIR/USER.md" "$BACKUP_ROOT/" 2>/dev/null || true
cp "$WORKSPACE_DIR/TOOLS.md" "$BACKUP_ROOT/" 2>/dev/null || true
cp "$WORKSPACE_DIR/HEARTBEAT.md" "$BACKUP_ROOT/" 2>/dev/null || true
cp "$WORKSPACE_DIR/backup_openclaw.sh" "$BACKUP_ROOT/" 2>/dev/null || true

# Add changes
git add .

# Commit if there are changes
if [ -z "$(git status --porcelain)" ]; then
    echo "[$(date)] No changes to commit."
else
    git commit -m "$COMMIT_MESSAGE"
    echo "[$(date)] Changes committed."
    
    # Push changes
    echo "[$(date)] Pushing to remote..."
    # Ensure branch is main
    if git rev-parse --verify HEAD >/dev/null 2>&1; then
        if git push origin HEAD:main; then
            echo "[$(date)] Backup pushed successfully."
        else
            echo "ERROR: Git push failed. Please check git credentials."
        fi
    else
        # Initial commit might have failed if empty
        echo "WARNING: No commit made."
    fi
fi

echo "[$(date)] Backup process finished."
