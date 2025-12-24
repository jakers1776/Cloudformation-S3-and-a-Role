#!/bin/bash

STACK_NAME="${1:-my-s3-stack}"
BUCKET_NAME="${2:-}"

echo "Deploying stack: $STACK_NAME"

if [ -z "$BUCKET_NAME" ]; then
    aws cloudformation create-stack \
        --stack-name "$STACK_NAME" \
        --template-body file://template.yaml \
        --capabilities CAPABILITY_NAMED_IAM
else
    aws cloudformation create-stack \
        --stack-name "$STACK_NAME" \
        --template-body file://template.yaml \
        --parameters ParameterKey=BucketName,ParameterValue="$BUCKET_NAME" \
        --capabilities CAPABILITY_NAMED_IAM
fi

echo "Waiting for stack creation..."
aws cloudformation wait stack-create-complete --stack-name "$STACK_NAME"
echo "Stack created successfully!"