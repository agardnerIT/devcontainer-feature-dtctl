#!/bin/bash

# This test file runs against the v0_24_0 scenario and validates the pinned version.

set -e

source dev-container-features-test-lib

check "dtctl pinned version is installed" bash -c "dtctl version | grep '0.24.0'"

reportResults