#!/bin/bash
# Cleanup script for Android test project

echo "Cleaning up Android test project..."

# Remove development files
echo "Removing Python cache files..."
find . -name "__pycache__" -type d -exec rm -rf {} + 2>/dev/null
find . -name "*.pyc" -delete 2>/dev/null

# Remove log and temp files
echo "Removing log and temp files..."
find . -name "*.log" -delete 2>/dev/null
find . -name "*.tmp" -delete 2>/dev/null
find . -name "*.bak" -delete 2>/dev/null
find . -name "*~" -delete 2>/dev/null

# Remove test files that are not part of main structure
echo "Removing test development files..."
rm -f Tests/SIMPLE_TEST.robot
rm -f Tests/WORKING_ONBOARDING_TEST.robot  
rm -f Tests/KEYWORD_TEST.robot

# Remove entire Disabled folder (confirm it's not needed)
if [ -d "Tests/Disabled" ]; then
    echo "Removing Disabled folder..."
    rm -rf Tests/Disabled
fi

if [ -d "Resources/keywords/Disabled" ]; then
    echo "Removing Disabled keywords..."
    rm -rf Resources/keywords/Disabled
fi

if [ -d "Resources/locators/Disabled" ]; then
    echo "Removing Disabled locators..."
    rm -rf Resources/locators/Disabled
fi

echo "Android test project cleanup complete!"
