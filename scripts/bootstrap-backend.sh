#!/bin/bash
set -e
# Usage: ./bootstrap-backend.sh <s3-bucket-name> <dynamodb-table-name> <region>
BUCKET=${1:-atique-eks-terraform-state}
TABLE=${2:-terraform-lock}
REGION=${3:-ap-northeast-1}

echo "Creating S3 bucket: $BUCKET in $REGION"
aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" --create-bucket-configuration LocationConstraint="$REGION" || true
aws s3api put-bucket-versioning --bucket "$BUCKET" --versioning-configuration Status=Enabled
aws s3api put-bucket-encryption --bucket "$BUCKET" --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

echo "Creating DynamoDB table: $TABLE"
aws dynamodb create-table --table-name "$TABLE" --attribute-definitions AttributeName=LockID,AttributeType=S --key-schema AttributeName=LockID,KeyType=HASH --billing-mode PAY_PER_REQUEST --region "$REGION" || true

echo "Backend bootstrap complete."
