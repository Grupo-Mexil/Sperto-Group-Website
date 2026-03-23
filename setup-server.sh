#!/bin/bash
# ============================================================
#  setup-server.sh  –  הרצה חד-פעמית על השרת (DirectAdmin)
#  כיצד להריץ:
#    bash setup-server.sh
# ============================================================

REPO_URL="https://github.com/Grupo-Mexil/gruposist-website.git"
BRANCH="main"
PUBLIC_HTML="/domains/gruposist.com/public_html"
PRIVATE_HTML="/domains/gruposist.com/private_html"
LOG_FILE="$PRIVATE_HTML/deploy.log"

set -e

echo "=== הגדרת Git Auto-Deploy ==="

# 1. יצירת קובץ log ב-private_html (לא נגיש מהאינטרנט)
mkdir -p "$PRIVATE_HTML"
touch "$LOG_FILE"
echo "[$(date)] Setup started" >> "$LOG_FILE"

# 2. גיבוי public_html קיים (אם אין כבר גיבוי)
if [ -d "$PUBLIC_HTML" ] && [ ! -d "${PUBLIC_HTML}.bk" ]; then
    echo "יוצר גיבוי של public_html..."
    cp -r "$PUBLIC_HTML" "${PUBLIC_HTML}.bk"
fi

# 3. בדוק אם כבר יש git repo
if [ -d "$PUBLIC_HTML/.git" ]; then
    echo "Git repo קיים — מושך עדכונים..."
    git -C "$PUBLIC_HTML" fetch origin "$BRANCH"
    git -C "$PUBLIC_HTML" reset --hard "origin/$BRANCH"
else
    echo "מאתחל git repo חדש ב-public_html..."
    # שמור קבצים קיימים בצד
    TEMP_BACKUP=$(mktemp -d)
    cp -r "$PUBLIC_HTML/." "$TEMP_BACKUP/" 2>/dev/null || true

    # Clone
    git clone --branch "$BRANCH" --single-branch "$REPO_URL" "$PUBLIC_HTML"

    echo "Git clone הושלם."
fi

echo ""
echo "=== הגדרה הושלמה! ==="
echo ""
echo "שלבים הבאים:"
echo "1. פתח את GitHub → gruposist-website → Settings → Webhooks"
echo "2. לחץ 'Add webhook'"
echo "3. הגדר:"
echo "   Payload URL : https://gruposist.com/deploy.php"
echo "   Content type: application/json"
echo "   Secret      : 4614870f5473340c835ea2a94985e591f8da98ee06bd5cf30762e2359192e2ee"
echo "   Events      : Just the push event"
echo ""
echo "כדי לבדוק שהכל עובד: git -C $PUBLIC_HTML log --oneline -5"
