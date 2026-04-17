#!/bin/bash

# This test file will be executed against an auto-generated devcontainer.json that
# includes the 'dtctl' Feature with no options.

set -e

# Optional: Import test library bundled with the devcontainer CLI
source dev-container-features-test-lib

# Feature-specific tests
check "dtctl command is available" bash -c "command -v dtctl"
check "dtctl returns version information" bash -c "dtctl version | grep -i 'dtctl'"

# Report results
reportResults