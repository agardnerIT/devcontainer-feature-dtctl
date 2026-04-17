#!/bin/bash

# The 'test/_global' folder is a special test folder that is not tied to a single feature.
#
# This test file is executed against a running container constructed
# from the value of 'dtctl_only' in test/_global/scenarios.json.

set -e

# Optional: Import test library bundled with the devcontainer CLI
source dev-container-features-test-lib

check "check dtctl is available" bash -c "dtctl version | grep -i 'dtctl'"

# Report result
reportResults
