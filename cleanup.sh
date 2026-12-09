#!/bin/bash
# Keep the 3 latest Docker images for each given image name and delete older ones.
# Usage: ./cleanup.sh [-n] image1 [image2 ...]
#   -n  dry run (only show what would be deleted)

KEEP=3
DRY_RUN=false

if [ "$1" = "-n" ]; then
  DRY_RUN=true
  shift
fi

if [ $# -eq 0 ]; then
  echo "Usage: $0 [-n] image1 [image2 ...]"
  exit 1
fi

for IMAGE in "$@"
do
  echo "Cleaning up: $IMAGE"

  OLD_IDS=$(docker images "$IMAGE" -q | awk '!seen[$0]++' | tail -n +$((KEEP + 1)))

  if [ -z "$OLD_IDS" ]; then
    echo "  Nothing to delete."
    continue
  fi

  for ID in $OLD_IDS
  do
    if [ "$DRY_RUN" = true ]; then
      echo "  [dry run] would delete: $ID"
    else
      echo "  Deleting image: $ID"
      docker rmi -f "$ID" || echo "  Could not delete $ID"
    fi
  done
done

echo "Done."
