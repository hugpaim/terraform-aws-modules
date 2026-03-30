cat > environments/dev/outputs.tf << 'EOF'
output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "ec2_public_ip" {
  description = "Public IP of the dev server"
  value       = module.ec2.public_ip
}

output "ec2_instance_id" {
  description = "EC2 instance ID"
  value       = module.ec2.instance_id
}

output "s3_bucket" {
  description = "S3 bucket name"
  value       = module.s3.bucket_id
}

output "ssh_command" {
  description = "SSH command to connect"
  value       = "ssh -i ~/.ssh/your-key.pem ec2-user@${module.ec2.public_ip}"
}
EOF
