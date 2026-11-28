set -euo pipefail

REGION="ap-south-1"
INSTANCE_ID="i-0492816b5eba7aeb5"
CONTAINER="crm"

if [[ "$(docker inspect --format '{{.State.Running}}' "$CONTAINER" 2>/dev/null || true)" == "true" ]]; then
  STATUS=1
else
  STATUS=0
fi

aws cloudwatch put-metric-data \
  --region "$REGION" \
  --namespace "FrappeCRM/Docker" \
  --metric-name "Running" \
  --dimensions "InstanceId=$INSTANCE_ID,ContainerName=$CONTAINER" \
  --value "$STATUS" --unit Count
