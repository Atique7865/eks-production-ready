#!/bin/bash
set -e
# Usage: ./install-addons.sh <cluster-name> <region> <account-id>
CLUSTER=${1:-atique-eks}
REGION=${2:-ap-northeast-1}
ACCOUNT=${3:-YOUR_AWS_ACCOUNT_ID}

echo "Installing EKS managed addons..."
aws eks create-addon --cluster-name "$CLUSTER" --addon-name vpc-cni --region "$REGION" --resolve-conflicts OVERWRITE || true
aws eks create-addon --cluster-name "$CLUSTER" --addon-name coredns --region "$REGION" --resolve-conflicts OVERWRITE || true
aws eks create-addon --cluster-name "$CLUSTER" --addon-name kube-proxy --region "$REGION" --resolve-conflicts OVERWRITE || true

echo "Installing EBS CSI driver via Helm (kubernetes must be configured)..."
kubectl create namespace kube-system || true
helm repo add aws-ebs-csi-driver https://kubernetes-sigs.github.io/aws-ebs-csi-driver || true
helm repo update || true
helm upgrade --install aws-ebs-csi-driver aws-ebs-csi-driver/aws-ebs-csi-driver --namespace kube-system --set controller.serviceAccount.create=false --set controller.serviceAccount.name=ebs-csi-controller-sa || true

echo "Installing AWS Load Balancer Controller via Helm..."
helm repo add eks https://aws.github.io/eks-charts || true
helm repo update || true
kubectl apply -k "github.com/aws/eks-charts/stable/aws-load-balancer-controller//crds?ref=master" || true
helm upgrade -i aws-load-balancer-controller eks/aws-load-balancer-controller -n kube-system --set clusterName=$CLUSTER --set serviceAccount.create=false --set serviceAccount.name=aws-load-balancer-controller || true

echo "Addons install commands executed. Check pods in kube-system namespace."
kubectl get pods -n kube-system
