provider "aws" {
  region = var.aws_region
}

module "vpc" {
  source = "../modules/vpc"

  vpc_name        = var.vpc_name
  vpc_cidr        = var.vpc_cidr
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets
  azs = var.azs
  enable_nat_gateway = var.enable_nat_gateway
  create_eip         = var.create_eip
  create_ec2_sg      = var.create_ec2_sg
  ec2_ingress_rules = var.ec2_ingress_rules
  db_port = var.db_port
}

module "ec2-OpenVPN" {
  source            = "../modules/ec2"
  ami_id            = var.ami_id
  instance_type     = var.instance_type
  subnet_id         = module.vpc.public_subnet_ids[0]
  security_group_ids = [module.vpc.ec2_sg_id]
  instance_name     = var.instance_name
  key_name          = var.keypair
  enable_ssm        = var.enable_ssm
  environment       = var.environment
   user_data = file("OpenVpn.sh")
  
  
}

module "ec2-Private" {
  source            = "../modules/ec2"
  ami_id            = var.ami_id
  instance_type     = var.instance_type
  subnet_id         = module.vpc.private_subnet_ids[0]
  security_group_ids = [module.vpc.db_sg_id]
  instance_name     = var.instance_name2
  enable_ssm        = var.enable_ssm
  environment       = var.environment
  user_data         = file("Nginx.sh")
  depends_on = [module.ec2-OpenVPN]
  
}

# Extra security group rule for vpn 
resource "aws_security_group_rule" "vpn_access" {
  type              = "ingress"
  from_port         = var.db_port
  to_port           = var.db_port
  protocol          = "tcp"
  cidr_blocks       = ["172.27.224.0/20"]  # Default/Dynamic VPN subnet
  security_group_id = module.vpc.db_sg_id
}