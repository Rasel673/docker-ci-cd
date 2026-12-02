#!/bin/bash

# ১. ভেরিয়েবল সেটআপ (Variables)
PROJECT_DIR="$HOME/webapp-project"
BACKUP_DIR="$PROJECT_DIR/backups"
RESTORE_DIR="$PROJECT_DIR/restore_test"
TIMESTAMP=$(date +%Y-%m-%d_%H%M%S)

# ২. ব্যাকআপ ফাংশন (Function)
create_backup() {
    echo "🔍 প্রজেক্ট ডিরেক্টরি চেক করা হচ্ছে..."
    
    # কন্ডিশন: config ফোল্ডারটি বিদ্যমান আছে কি না তা যাচাই
    if [ -d "$PROJECT_DIR/config" ]; then
        FILE_NAME="$BACKUP_DIR/backup_$TIMESTAMP.tar.gz"
        tar -czf "$FILE_NAME" -C "$PROJECT_DIR" config logs
        echo "✅ ব্যাকআপ সফলভাবে তৈরি হয়েছে: $FILE_NAME"
    else
        echo "❌ এরর: config ফোল্ডারটি খুঁজে পাওয়া যায়নি!"
        exit 1
    fi
}

# ৩. পুরনো ব্যাকআপ ক্লিনআপ ফাংশন (Loop & Condition)
cleanup_old_backups() {
    echo "🧹 পুরনো ব্যাকআপ ফাইলগুলো চেক করা হচ্ছে..."
    COUNT=0
    
    # লুপ: নতুন থেকে পুরনো ক্রমানুসারে সব .tar.gz ফাইল চেক করবে
    for FILE in $(ls -t "$BACKUP_DIR"/*.tar.gz 2>/dev/null); do
        COUNT=$((COUNT + 1))
        if [ $COUNT -gt 3 ]; then
            echo "🗑️ ৩টির বেশি হওয়ায় পুরনো ফাইল ডিলিট করা হচ্ছে: $(basename "$FILE")"
            rm -f "$FILE"
        fi
    done
}

# ৪. রিস্টোর ফাংশন (Restore Logic)
test_restore() {
    LATEST_BACKUP=$(ls -t "$BACKUP_DIR"/*.tar.gz 2>/dev/null | head -n 1)
    
    if [ -z "$LATEST_BACKUP" ]; then
        echo "❌ রিস্টোর করার মতো কোনো ব্যাকআপ ফাইল পাওয়া যায়নি।"
        exit 1
    fi

    echo "📦 সর্বশেষ ব্যাকআপ রিস্টোর করা হচ্ছে: $(basename "$LATEST_BACKUP")"
    mkdir -p "$RESTORE_DIR"
    tar -xzf "$LATEST_BACKUP" -C "$RESTORE_DIR"
    echo "✅ ফাইলগুলো সফলভাবে $RESTORE_DIR ফোল্ডারে রিস্টোর হয়েছে!"
    ls -la "$RESTORE_DIR"
}

# ৫. মেইন কন্ট্রোল লজিক (User Input / Arguments)
case "$1" in
    backup)
        create_backup
        cleanup_old_backups
        ;;
    restore)
        test_restore
        ;;
    clean)
        rm -rf "$RESTORE_DIR"
        echo "✨ $RESTORE_DIR ফোল্ডারটি পরিষ্কার করা হয়েছে।"
        ;;
    *)
        echo "ব্যবহারবিধি: $0 {backup|restore|clean}"
        exit 1
        ;;
esac
