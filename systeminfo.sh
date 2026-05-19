#!/bin/bash

# Purpose: Display system information
echo "System Information"

# Kernel name
echo "Kernel Name: $(uname -s)"

# Kernel release
echo "Kernel Release: $(uname -r)"

# Processor type
echo "Processor Type: $(uname -p)"

# Operating system
echo "Operating System: $(uname -o)"

echo "Favorite Editor Info"
EDITOR_NAME="nano"

# Locate editor
echo "Editor Location: $(which $EDITOR_NAME)"

# Locate documentation
echo "Documentation Location:"
man -w $EDITOR_NAME
