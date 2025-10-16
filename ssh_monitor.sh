#!/bin/bash
# Simple SSH Attack Detector
# File: ssh_monitor.sh

# ========== CONFIGURATION ==========
LOG_FILE="./auth.log"
REPORT_DIR="$HOME/security_reports"
REPORT_FILE="$REPORT_DIR/attack_report_$(date +%Y%m%d_%H%M).txt"

# Create report directory
mkdir -p $REPORT_DIR

# ========== START REPORT ==========
echo "=====================================" > $REPORT_FILE
echo "   SSH SECURITY MONITOR REPORT" >> $REPORT_FILE
echo "   Date: $(date)" >> $REPORT_FILE
echo "=====================================" >> $REPORT_FILE

# ========== 1. GREP: Find Failed Login Attempts ==========
echo -e "\n[1] FAILED LOGIN ATTEMPTS:" >> $REPORT_FILE
echo "-----------------------------------" >> $REPORT_FILE

# Count total failed attempts (grep -c)
total_failed=$(grep -c "Failed password" $LOG_FILE)
echo "Total Failed Logins: $total_failed" >> $REPORT_FILE

# ========== 2. AWK: Extract and Count Attack IPs ==========
echo -e "\n[2] TOP ATTACKER IPs:" >> $REPORT_FILE
echo "-----------------------------------" >> $REPORT_FILE

grep "Failed password" $LOG_FILE | \
awk '{print $(NF-3)}' | \
sort | uniq -c | sort -rn | head -5 | \
awk '{printf "IP: %-15s  Attempts: %d\n", $2, $1}' >> $REPORT_FILE

# ========== 3. SED: Find Attacks on Root User ==========
echo -e "\n[3] ATTACKS ON ROOT USER:" >> $REPORT_FILE
echo "-----------------------------------" >> $REPORT_FILE

grep "Failed password" $LOG_FILE | \
grep "for root" | \
sed 's/.*from /Attacker: /' | \
head -5 >> $REPORT_FILE

# ========== 4. GREP -E: Extract All Attack IPs (using regex) ==========
echo -e "\n[4] ALL ATTACKER IPs (Unique):" >> $REPORT_FILE
echo "-----------------------------------" >> $REPORT_FILE

grep "Failed password" $LOG_FILE | \
grep -oE '[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}' | \
sort -u | \
sed 's/^/- /' >> $REPORT_FILE

# ========== 5. SOFT LINK: Create link to latest report ==========
ln -sf $REPORT_FILE $REPORT_DIR/latest_report.txt
echo -e "\n✓ Soft link created: $REPORT_DIR/latest_report.txt"

# ========== 6. HARD LINK: Create backup ==========
ln $REPORT_FILE $REPORT_DIR/backup_report.txt
echo "✓ Hard link backup created: $REPORT_DIR/backup_report.txt"

# ========== DISPLAY REPORT ==========
echo -e "\n======================================"
echo "REPORT GENERATED SUCCESSFULLY!"
echo "======================================"
cat $REPORT_FILE

echo -e "\n📁 Reports saved in: $REPORT_DIR"
echo "📄 View latest: cat $REPORT_DIR/latest_report.txt"
