#!/bin/bash

#  Script by Binoop John | Date :20262701 | @ UCFIT
# This script tokrst.sh is for the "SecureToken turn Off then On"  on mac devices to resolve the keychain sync issue after the password change
# 
# Function to display help menu 
show_help() {
    cat <<EOF
Usage: sudo $0 <AdminUsername> <Target_User's_NID>

DESCRIPTION:
    Resets the SecureToken for a domain or local user and 
    updates the Preboot volume to fix Keychain sync issues.

OPTIONS:
    -h, --help    Show this help message and exit

EXAMPLE:
    sudo $0 Local_Admin user_NID
EOF
}

# Check for help flags
case "$1" in
    -h|--help)
        show_help
        exit 0
        ;;
esac

ADMIN_USER=$1
TARGET_USER=$2

# Check if both arguments are provided
if [ -z "$ADMIN_USER" ] || [ -z "$TARGET_USER" ]; then
    echo "Usage: sudo $0 <AdminUsername> <TargetUsername>"
    exit 1
fi

echo " Stage 1: Resetting SecureToken using sysadminctl command for $TARGET_USER "

# Turn Token OFF 
echo "Disabling SecureToken (Enter Admin password first promt, on second prompt Enter Target user password)..."
sysadminctl -adminUser "$ADMIN_USER" -adminPassword - -secureTokenOff "$TARGET_USER" -password -

if [ $? -ne 0 ]; then
    echo "ERROR: Failed to re-enable SecureToken. Exiting script."
    exit 1
fi

# Turn Token ON 
echo "Stage 2: Enabling SecureToken (Enter Admin password first promt, on second prompt Enter Target user password)..."
sysadminctl -adminUser "$ADMIN_USER" -adminPassword - -secureTokenOn "$TARGET_USER" -password -

if [ $? -ne 0 ]; then
    echo "ERROR: Failed to re-enable SecureToken. Exiting script."
    exit 1
fi

echo ""
echo "Stage 3:  Syncing to Boot Volume "
# Update the Preboot partition so the changes are active at startup
echo "Updating APFS Preboot... this may take a moment."
diskutil apfs updatePreboot /

echo ""
echo "Final Stage: Verify the token status"
sysadminctl -secureTokenStatus "$TARGET_USER"

echo "------------------------------------------------------------"
echo "*-*-*-*-*-*-*-*-*-DONE!!! Please RESTART-*-*-*-*-*-*-*-*-*-*"
echo "-------------------------BPJ-UCFIT--------------------------"
echo ""

# Following script will give you Restart Option 
read -p "Process complete. Do you want to restart now? (Y/N): " confirm
if [[ "$confirm" =~ ^[Yy]$ ]]; then
    echo "Restarting..."
    sudo shutdown -r now
else
    echo " Exiting. WARNING !!!! Please remember to restart manually for changes to take effect !!!!"
    exit 0
fi
