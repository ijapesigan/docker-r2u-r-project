#!/bin/bash

set -e

if [ -f /run/secrets/GITHUB_PAT ]; then
    GITHUB_PAT=$(cat /run/secrets/GITHUB_PAT)
    export GITHUB_PAT
fi

if [ -n "$GITHUB_PAT" ]; then
    echo "GITHUB_PAT is set (length=$(echo -n "$GITHUB_PAT" | wc -c))"
else
    echo "GITHUB_PAT NOT set"
fi

# the r2u repository (r2u.stat.illinois.edu) times out now and then, and
# bspm turns apt's warning into an error. Retry each download more often
# (apt's default is 3 tries within seconds), and wait for the repository
# before the first install
echo 'Acquire::Retries "10";' > /etc/apt/apt.conf.d/80-retries
for i in 1 2 3 4 5 6; do
    if apt-get update -o APT::Update::Error-Mode=any; then
        break
    fi
    echo "apt-get update failed (try ${i} of 6); waiting 60 s"
    sleep 60
done

bash install-apt.sh
bash install-cran.sh
bash rproject_sys.sh
bash rproject.sh
bash install-github.sh
bash custom.sh
bash check.sh
bash post.sh
