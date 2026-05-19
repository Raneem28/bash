#!/bin/bash

REG="2023597"
TAR_FILE="assignment2_${REG}.tar.gz"             # Output tarball name

echo "Creating submission tarball..."

# - includes ALL .sh files automatically
# - uses compression (gzip)
# - creates a single archive file

tar -czf "$TAR_FILE" *.sh

# Check if tarball was created successfully
if [ -f "$TAR_FILE" ]; then
    echo "Tarball created successfully: $TAR_FILE"

    # Show size of the file
    echo "File size: $(du -h "$TAR_FILE" | awk '{print $1}')"

    # Show contents of the tar file
    echo "Files included:"
    tar -tzf "$TAR_FILE"

    echo ""
    echo "Upload '$TAR_FILE' to Microsoft Teams."
else
    echo "Error: Tarball creation failed."
    exit 1
fi

echo "Submission script completed."
