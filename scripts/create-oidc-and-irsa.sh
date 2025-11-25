#!/bin/bash
set -e
# Usage: ./create-oidc-and-irsa.sh <cluster-name> <region> <aws-account-id>
CLUSTER=${1:-atique-eks}
REGION=${2:-ap-northeast-1}
ACCOUNT=${3:-YOUR_AWS_ACCOUNT_ID}

echo "Fetching OIDC issuer for cluster $CLUSTER..."
OIDC_ISSUER=$(aws eks describe-cluster --name "$CLUSTER" --region "$REGION" --query "cluster.identity.oidc.issuer" --output text)
echo "OIDC issuer: $OIDC_ISSUER"

OIDC_URL_HOST=$(echo $OIDC_ISSUER | sed -e 's|https://||')
echo "Creating IAM OIDC provider..."
aws iam list-open-id-connect-providers --query "OpenIDConnectProviderList[?contains(Arn, '$OIDC_URL_HOST')]" --output text || true

aws iam create-open-id-connect-provider   --url "$OIDC_ISSUER"   --client-id-list sts.amazonaws.com   --thumbprint-list 9e99a48a9960b14926bb7f3b02e22da0afd10e3b || echo "provider may already exist"

echo "Creating IRSA role for EBS CSI driver..."
cat > /tmp/assume-policy-ebs.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {"Federated": "arn:aws:iam::${ACCOUNT}:oidc-provider/${OIDC_URL_HOST}"},
    "Action": "sts:AssumeRoleWithWebIdentity",
    "Condition": {
      "StringEquals": {
        "${OIDC_URL_HOST}:sub": "system:serviceaccount:kube-system:ebs-csi-controller-sa"
      }
    }
  }]
}
EOF

aws iam create-role --role-name AmazonEKS_EBS_CSI_DriverRole --assume-role-policy-document file:///tmp/assume-policy-ebs.json || echo "role may already exist"
aws iam attach-role-policy --role-name AmazonEKS_EBS_CSI_DriverRole --policy-arn arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy || true

echo "Creating IRSA role for ALB Controller..."
cat > /tmp/assume-policy-alb.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {"Federated": "arn:aws:iam::${ACCOUNT}:oidc-provider/${OIDC_URL_HOST}"},
    "Action": "sts:AssumeRoleWithWebIdentity",
    "Condition": {
      "StringEquals": {
        "${OIDC_URL_HOST}:sub": "system:serviceaccount:kube-system:aws-load-balancer-controller"
      }
    }
  }]
}
EOF

aws iam create-role --role-name AmazonEKS_ALB_ControllerRole --assume-role-policy-document file:///tmp/assume-policy-alb.json || echo "role may already exist"
aws iam attach-role-policy --role-name AmazonEKS_ALB_ControllerRole --policy-arn arn:aws:iam::aws:policy/AWSLoadBalancerControllerIAMPolicy || true

echo "IRSA roles created (or already existed)."
