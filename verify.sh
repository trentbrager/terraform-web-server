#!/usr/bin/env bash
# Checks the deployed infrastructure and saves the results to verification-output.txt

exec > >(tee verification-output.txt) 2>&1
export AWS_PAGER=""
REGION=$(aws configure get region)

ALB=$(terraform output -raw load_balancer_endpoint)
DB=$(terraform output -raw rds_endpoint)
DB_HOST=${DB%:*}
VPC_ID=$(aws ec2 describe-vpcs --filters Name=tag:Name,Values=hw-vpc --query "Vpcs[0].VpcId" --output text)
WEB_SG=$(aws ec2 describe-security-groups --filters Name=group-name,Values=hw-web-sg --query "SecurityGroups[0].GroupId" --output text)
DB_SG=$(aws ec2 describe-security-groups --filters Name=group-name,Values=hw-db-sg --query "SecurityGroups[0].GroupId" --output text)
WEB1=$(aws ec2 describe-instances --filters Name=vpc-id,Values="$VPC_ID" Name=instance-state-name,Values=running --query "Reservations[0].Instances[0].InstanceId" --output text)

echo "Date: $(date)  Region: $REGION"

echo -e "\n== Terraform outputs =="
terraform output

echo -e "\n== Subnets =="
aws ec2 describe-subnets --filters Name=vpc-id,Values="$VPC_ID" \
  --query "sort_by(Subnets,&AvailabilityZone)[].[Tags[?Key=='Name']|[0].Value,AvailabilityZone,CidrBlock,SubnetId]" \
  --output table

echo -e "\n== Web servers =="
aws ec2 describe-instances --filters Name=vpc-id,Values="$VPC_ID" Name=instance-state-name,Values=running \
  --query "Reservations[].Instances[].[Tags[?Key=='Name']|[0].Value,InstanceId,Placement.AvailabilityZone,SubnetId,PublicIpAddress]" \
  --output table

echo -e "\n== Web server SG rules =="
aws ec2 describe-security-groups --group-ids "$WEB_SG" \
  --query "SecurityGroups[0].IpPermissions[].[IpProtocol,FromPort,IpRanges[0].CidrIp]" --output table

echo -e "\n== Database SG rules =="
aws ec2 describe-security-groups --group-ids "$DB_SG" \
  --query "SecurityGroups[0].IpPermissions[].[IpProtocol,FromPort,UserIdGroupPairs[0].GroupId]" --output table
echo "Web server SG: $WEB_SG"

echo -e "\n== RDS =="
aws rds describe-db-instances --db-instance-identifier hw-mysql \
  --query "DBInstances[].[DBInstanceIdentifier,Engine,EngineVersion,DBInstanceStatus,PubliclyAccessible]" --output table
aws rds describe-db-instances --db-instance-identifier hw-mysql \
  --query "DBInstances[0].DBSubnetGroup.Subnets[].[SubnetIdentifier,SubnetAvailabilityZone.Name]" --output table

echo -e "\n== Target health =="
TG_ARN=$(aws elbv2 describe-target-groups --names hw-web-tg --query "TargetGroups[0].TargetGroupArn" --output text)
aws elbv2 describe-target-health --target-group-arn "$TG_ARN" \
  --query "TargetHealthDescriptions[].[Target.Id,TargetHealth.State]" --output table

echo -e "\n== Load balancing (8 requests to http://$ALB) =="
for i in $(seq 1 8); do
  curl -s "http://$ALB/"
  echo
done

echo -e "\n== MySQL port from web server 1 (SSM) =="
CMD_ID=$(aws ssm send-command --instance-ids "$WEB1" --document-name AWS-RunShellScript \
  --parameters "{\"commands\":[\"timeout 5 bash -c '</dev/tcp/$DB_HOST/3306' && echo 'Port 3306 open' || echo 'Port 3306 closed'\"]}" \
  --query Command.CommandId --output text)
aws ssm wait command-executed --command-id "$CMD_ID" --instance-id "$WEB1" 2>/dev/null
aws ssm get-command-invocation --command-id "$CMD_ID" --instance-id "$WEB1" \
  --query "[Status,StandardOutputContent]" --output text

echo -e "\n== MySQL port from outside the VPC (should fail) =="
if curl -s --connect-timeout 5 "telnet://$DB_HOST:3306" </dev/null >/dev/null; then
  echo "Connected (unexpected)"
else
  echo "Could not connect (expected)"
fi
