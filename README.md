# Terraform Homework

Based on the Terraform lab.

## Resources

- VPC with 2 public and 2 private subnets in 2 AZs
- A web server in each public subnet (user data from the CloudFormation assignment)
- RDS MySQL using the private subnets
- Web server SG: port 80 from anywhere
- RDS SG: port 3306 from the web server SG only
- Application Load Balancer for the web servers

The EC2 instance names come from the `instance1_name` and `instance2_name` variables in `terraform.tfvars`.

## Deploy

```
terraform init
terraform plan
terraform apply
```

## Verify

```
./verify.sh
```

## Clean up

```
terraform destroy
```
