# Terraform Homework

## Resources

- VPC with 2 public and 2 private subnets in 2 AZs
- A web server in each public subnet
- RDS MySQL using the private subnets
- Web server SG: port 80 from anywhere
- RDS SG: port 3306 from the web server SG only
- Application Load Balancer for the web servers

The EC2 instance names from the variables in `terraform.tfvars`.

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
