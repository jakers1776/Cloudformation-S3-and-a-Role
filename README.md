# AWS S3 Bucket with IAM Role - CloudFormation Template

A CloudFormation template that creates an S3 bucket with security best practices and an IAM role with full access to the bucket.

## Features

- ✅ S3 bucket with versioning enabled
- ✅ Public access blocked by default
- ✅ Server-side encryption (AES256)
- ✅ IAM role with full bucket access
- ✅ Configurable bucket name
- ✅ Secure by default configuration

## Prerequisites

- AWS CLI installed and configured
- AWS account with appropriate permissions
- IAM permissions to create S3 buckets and IAM roles

## Quick Start

### Deploy with default settings (auto-generated bucket name)

```bash
aws cloudformation create-stack \
  --stack-name my-s3-stack \
  --template-body file://template.yaml \
  --capabilities CAPABILITY_NAMED_IAM
```

### Deploy with custom bucket name

```bash
aws cloudformation create-stack \
  --stack-name my-s3-stack \
  --template-body file://template.yaml \
  --parameters ParameterKey=BucketName,ParameterValue=my-unique-bucket-name \
  --capabilities CAPABILITY_NAMED_IAM
```

## Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| BucketName | String | (empty) | Optional custom name for the S3 bucket. If empty, AWS generates a unique name. |

## Resources Created

### S3 Bucket
- **Versioning**: Enabled
- **Encryption**: AES256 server-side encryption
- **Public Access**: Blocked (all public access settings enabled)
- **Tags**: ManagedBy: CloudFormation

### IAM Role
- **Name**: `{StackName}-S3FullAccessRole`
- **Trust Policy**: Can be assumed by EC2 and Lambda services
- **Permissions**: Full access to the created S3 bucket

### IAM Policy
- **Name**: S3BucketFullAccess
- **Actions**: `s3:*` on the bucket and all objects within it

## Outputs

| Output | Description | Export Name |
|--------|-------------|-------------|
| BucketName | Name of the created S3 bucket | `{StackName}-BucketName` |
| BucketArn | ARN of the created S3 bucket | `{StackName}-BucketArn` |
| RoleName | Name of the IAM role | `{StackName}-RoleName` |
| RoleArn | ARN of the IAM role | `{StackName}-RoleArn` |

## Usage Examples

### Get stack outputs

```bash
aws cloudformation describe-stacks \
  --stack-name my-s3-stack \
  --query 'Stacks[0].Outputs'
```

### Update stack

```bash
aws cloudformation update-stack \
  --stack-name my-s3-stack \
  --template-body file://template.yaml \
  --capabilities CAPABILITY_NAMED_IAM
```

### Delete stack

```bash
# Empty the bucket first (required before deletion)
aws s3 rm s3://YOUR-BUCKET-NAME --recursive

# Delete the stack
aws cloudformation delete-stack --stack-name my-s3-stack
```

### Use the role with EC2

Attach the role to an EC2 instance profile:

```bash
# Create instance profile
aws iam create-instance-profile \
  --instance-profile-name MyS3AccessProfile

# Add role to instance profile
aws iam add-role-to-instance-profile \
  --instance-profile-name MyS3AccessProfile \
  --role-name my-s3-stack-S3FullAccessRole

# Associate with EC2 instance
aws ec2 associate-iam-instance-profile \
  --instance-id i-1234567890abcdef0 \
  --iam-instance-profile Name=MyS3AccessProfile
```

### Use the role with Lambda

Reference the role ARN when creating a Lambda function:

```bash
ROLE_ARN=$(aws cloudformation describe-stacks \
  --stack-name my-s3-stack \
  --query 'Stacks[0].Outputs[?OutputKey==`RoleArn`].OutputValue' \
  --output text)

aws lambda create-function \
  --function-name my-function \
  --runtime python3.11 \
  --role $ROLE_ARN \
  --handler lambda_function.lambda_handler \
  --zip-file fileb://function.zip
```

## Security Considerations

- The IAM role grants **full access** (`s3:*`) to the bucket. Consider restricting permissions based on your use case.
- Public access is blocked by default - modify the `PublicAccessBlockConfiguration` if needed.
- The role can be assumed by EC2 and Lambda services. Modify the `AssumeRolePolicyDocument` to restrict access further.
- Bucket versioning is enabled to protect against accidental deletions.

## Customization

### Modify role trust policy

To allow only specific EC2 instances or add other services:

```yaml
AssumeRolePolicyDocument:
  Version: '2012-10-17'
  Statement:
    - Effect: Allow
      Principal:
        Service:
          - ec2.amazonaws.com
          - lambda.amazonaws.com
          - ecs-tasks.amazonaws.com  # Add ECS
      Action: 'sts:AssumeRole'
```

### Restrict S3 permissions

To limit to read-only access:

```yaml
Statement:
  - Effect: Allow
    Action:
      - 's3:GetObject'
      - 's3:ListBucket'
    Resource:
      - !GetAtt S3Bucket.Arn
      - !Sub '${S3Bucket.Arn}/*'
```

### Add lifecycle rules

Add to the S3 bucket properties:

```yaml
LifecycleConfiguration:
  Rules:
    - Id: DeleteOldVersions
      Status: Enabled
      NoncurrentVersionExpirationInDays: 90
```

## Troubleshooting

### Stack creation fails with "BucketAlreadyExists"
S3 bucket names must be globally unique. Either:
- Leave `BucketName` empty for auto-generated name
- Choose a different, unique bucket name

### "User is not authorized to perform: iam:CreateRole"
Ensure your AWS user has permissions to create IAM resources, or add `--capabilities CAPABILITY_NAMED_IAM` to your command.

### Cannot delete stack - bucket not empty
S3 buckets must be empty before deletion:
```bash
aws s3 rm s3://YOUR-BUCKET-NAME --recursive
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License - feel free to use this template for your projects.