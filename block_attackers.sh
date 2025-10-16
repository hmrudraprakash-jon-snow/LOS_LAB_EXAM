#!/bin/bash
# Simple IP Blocker
# File: block_attackers.sh

REPORT_DIR="$HOME/security_reports"
BLOCKED_LIST="$REPORT_DIR/blocked_ips.txt"

echo "========================================="
echo "   AUTOMATIC IP BLOCKER"
echo "========================================="

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo " Please run with sudo"
    exit 1
fi

# Find IPs with more than 5 failed attempts
echo " Finding dangerous IPs..."

grep "Failed password" /var/log/auth.log | \
awk '{print $(NF-3)}' | \
sort | uniq -c | \
awk '$1 > 5 {print $2}' > $BLOCKED_LIST

# Count how many IPs found
ip_count=$(wc -l < $BLOCKED_LIST)

if [ $ip_count -eq 0 ]; then
    echo "No dangerous IPs found"
    exit 0
fi

echo "Found $ip_count IPs to block"
echo ""

# Block each IP
while read ip; do
    # Check if already blocked
    if iptables -L INPUT -n | grep -q "$ip"; then
        echo "$ip (already blocked)"
    else
        iptables -A INPUT -s $ip -j DROP
        echo "BLOCKED: $ip"
    fi
done < $BLOCKED_LIST

echo ""
echo "locking complete!"
echo " Blocked IPs saved in: $BLOCKED_LIST"

# Schedule auto-unblock in 24 hours using 'at'
echo "sudo iptables -F INPUT" | at now + 24 hours 2>/dev/null
echo " Scheduled auto-unblock in 24 hours (using 'at' command)"
