# 🚀 Terraform AWS Infrastructure (VPC + OpenVPN + Private EC2)

This project provisions a complete AWS infrastructure using **Terraform modules**, including:

* 🌐 Custom VPC (public + private subnets)
* 🔐 OpenVPN EC2 instance (public subnet)
* 🖥️ Private EC2 instance (private subnet)
* 🔒 Security groups with controlled access
* 🌍 NAT Gateway for private subnet internet access
* ⚙️ Optional SSM access (no SSH needed)

---

## 📁 Project Structure

```
.
├── main.tf
├── variables.tf
├── terraform.tfvars
├── outputs.tf
├── OpenVpn.sh
├── Nginx.sh
└── modules/
    ├── vpc/
    └── ec2/
```

---

## 🧠 Architecture Overview

```
                Internet
                    │
            ┌───────────────┐
            │  OpenVPN EC2  │  (Public Subnet)
            └───────────────┘
                    │
            (VPN Tunnel Access)
                    │
            ┌───────────────┐
            │ Private EC2   │  (Private Subnet)
            │   (Nginx)     │
            └───────────────┘
                    │
               NAT Gateway
                    │
                Internet
```

---

## ⚙️ What This Setup Does

### 1. VPC Module

* Creates a VPC with CIDR `10.0.0.0/16`
* Creates:

  * Public subnets
  * Private subnets
  * Internet Gateway
  * NAT Gateway (optional)
* Security Groups:

  * EC2 Security Group (public access rules)
  * DB/Private Security Group

---

### 2. OpenVPN EC2 (Public Instance)

* Deployed in **public subnet**
* Accessible from internet
* Ports open:

  * `22` (SSH restricted)
  * `80`, `443` (HTTP/HTTPS)
  * `943`, `1194` (OpenVPN)
* Uses:

  ```
  user_data = file("OpenVpn.sh")
  ```

---

### 3. Private EC2 (Nginx Server)

* Deployed in **private subnet**
* NOT accessible from internet
* Only accessible via:

  * VPN (OpenVPN instance)
* Uses:

  ```
  user_data = file("Nginx.sh")
  ```

---

### 4. Secure Internal Access

* Extra rule:

```hcl
resource "aws_security_group_rule" "vpn_access" {
  type              = "ingress"
  from_port         = var.db_port
  to_port           = var.db_port
  protocol          = "tcp"
  cidr_blocks       = ["172.27.224.0/20"]
  security_group_id = module.vpc.db_sg_id
}
```

✔ Allows VPN clients to access private EC2 (e.g., Nginx on port 80)

---

## 📥 Inputs (terraform.tfvars)

### VPC Configuration

```hcl
vpc_name = "My-VPC"
vpc_cidr = "10.0.0.0/16"

public_subnets  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnets = ["10.0.3.0/24", "10.0.4.0/24"]

azs = ["eu-north-1a", "eu-north-1b"]

enable_nat_gateway = true
create_eip         = true
create_ec2_sg      = true

db_port = "80"
```

---

### Security Rules

```hcl
ec2_ingress_rules = [
  { from_port = 22,  to_port = 22,  protocol = "tcp", cidr_blocks = ["YOUR_IP/32"] },
  { from_port = 80,  to_port = 80,  protocol = "tcp", cidr_blocks = ["0.0.0.0/0"] },
  { from_port = 443, to_port = 443, protocol = "tcp", cidr_blocks = ["0.0.0.0/0"] },
  { from_port = 943, to_port = 943, protocol = "tcp", cidr_blocks = ["0.0.0.0/0"] },
  { from_port = 1194,to_port = 1194,protocol = "udp", cidr_blocks = ["0.0.0.0/0"] }
]
```

---

### EC2 Configuration

```hcl
ami_id        = "ami-0d1c2e3f1e4c5a6b7"
instance_type = "t3.micro"

instance_name  = "VPN-Instance"
instance_name2 = "Private-Instance"

keypair    = "MYKEY"
enable_ssm = true
environment = "Dev"
```

---

## 📤 Outputs

```hcl
output "public_ip" {
  value = module.ec2-OpenVPN.public_ip
}
```

👉 After deployment:

```
terraform output public_ip
```

Use this IP to access OpenVPN.

---

## 🚀 How to Use

### 1. Initialize

```
terraform init
```

### 2. Format (optional)

```
terraform fmt
```

### 3. Plan

```
terraform plan
```

### 4. Apply

```
terraform apply
```

---

## 🔐 Access Flow

1. Connect to OpenVPN using public IP
2. VPN assigns IP from:

   ```
   172.27.224.0/20
   ```
3. Access private EC2 internally:

   ```
   http://<private-ip>
   ```

---

## ⚠️ Important Notes

* `db_port` is **string** → better to change to `number`
* Restrict SSH (`22`) to your IP only
* NAT Gateway costs money 💸
* Ensure:

  * Key pair exists in AWS
  * AMI is valid for region (`eu-north-1`)

---

## ✅ Best Practices Used

* Modular Terraform design
* Reusable VPC & EC2 modules
* Private/Public subnet separation
* Least privilege security groups
* Optional SSM (no SSH needed)
* Dependency handling:

```hcl
depends_on = [module.ec2-OpenVPN]
```

---

## 📌 Example Usage (Minimal)

```hcl
module "ec2-OpenVPN" {
  source            = "../modules/ec2"
  ami_id            = var.ami_id
  subnet_id         = module.vpc.public_subnet_ids[0]
  security_group_ids = [module.vpc.ec2_sg_id]
  user_data         = file("OpenVpn.sh")
}

module "ec2-Private" {
  source            = "../modules/ec2"
  subnet_id         = module.vpc.private_subnet_ids[0]
  security_group_ids = [module.vpc.db_sg_id]
  user_data         = file("Nginx.sh")
}
```

---

## 🎯 Summary

This setup gives you:

✔ Secure architecture (public + private separation)
✔ VPN-based internal access
✔ Scalable Terraform modules
✔ Production-style infrastructure design

---