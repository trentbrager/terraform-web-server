output "instance1_public_ip" {
  description = "Public IP of web server 1"
  value       = aws_instance.web_1.public_ip
}

output "instance2_public_ip" {
  description = "Public IP of web server 2"
  value       = aws_instance.web_2.public_ip
}

output "load_balancer_endpoint" {
  description = "DNS name of the load balancer"
  value       = aws_lb.web.dns_name
}

output "rds_endpoint" {
  description = "Endpoint of the RDS database"
  value       = aws_db_instance.mysql.endpoint
}
