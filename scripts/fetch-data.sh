#!/usr/bin/env bash

set -euo pipefail

REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
DEST_DIR="$REPO_ROOT/Allfiles/data"
DESTINATION_SET=false
FORCE=false

usage() {
    echo "Usage: $0 [--force] [destination-directory]"
    echo "Downloads the course sample CSV files; existing files are skipped unless --force is used."
}

while (($#)); do
    case "$1" in
        --force)
            FORCE=true
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        -*)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
        *)
            if [[ "$DESTINATION_SET" == true ]]; then
                echo "Only one destination directory may be specified." >&2
                usage >&2
                exit 2
            fi
            DEST_DIR="$1"
            DESTINATION_SET=true
            ;;
    esac
    shift
done

if ! command -v curl >/dev/null 2>&1; then
    echo "Error: curl is required but was not found." >&2
    exit 1
fi

mkdir -p -- "$DEST_DIR"

BASE_URL="https://raw.githubusercontent.com/MicrosoftLearning/DP-750T00-Implement-Data-Engineering-Solutions-using-Azure-Databricks/refs/heads/main/Allfiles/data"
FILES=(
    banking_customers.csv
    insurance_claims_raw.csv
    market_stats_wide.csv
    property_listings.csv
    property_sales.csv
    real_estate_agents.csv
    routes.csv
    solar_readings.csv
    students.csv
    telecom_cdrs.csv
    turbine_events.csv
)

for file in "${FILES[@]}"; do
    destination="$DEST_DIR/$file"
    if [[ -f "$destination" && "$FORCE" != true ]]; then
        echo "Skipping existing file: $destination"
        continue
    fi

    temporary_file="$(mktemp "$DEST_DIR/.${file}.XXXXXX")"
    if curl --fail --location --silent --show-error --retry 3 \
        "$BASE_URL/$file" --output "$temporary_file"; then
        if [[ ! -s "$temporary_file" ]]; then
            rm -f -- "$temporary_file"
            echo "Downloaded file is empty: $file" >&2
            exit 1
        fi
        mv -- "$temporary_file" "$destination"
        echo "Downloaded: $destination"
    else
        rm -f -- "$temporary_file"
        echo "Failed to download: $file" >&2
        exit 1
    fi
done
