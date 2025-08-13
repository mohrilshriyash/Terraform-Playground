##this file is used to configure the EC2 instance

#1 Key pair for SSH access
# Note : Ensure that the key pair is created before using ssh-keygen in the terminal

resource aws_key_pair my_key {
  key_name = "terra-key-ec2"
  #public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKbQ/65/6QNw2OK2weGROHVsNn6xPt9gua2CtlELkg1H hp@Shriyash"
  ## or use the file option to specify a public key file
  public_key= file("terra-key-ec2.pub") # terra-key-ec2.pub created by ssh-keygen
}
#2 VPC and Security Group Configuration

resource aws_default_vpc default {

  
}

#3 Security Group Configuration
resource aws_security_group my_security_group {
  name        = "my-security-group"
  description = "This will allow ports"
  vpc_id     = aws_default_vpc.default.id # interpolation to get the default VPC ID

##Interpolation is a way to reference other resources in Terraform from one block to another.

#4 Security Group Rules
  # Inbound and Outbound rules for the security group
  # Inbound rules allow incoming traffic to the instance, while outbound rules allow outgoing traffic from the instance.
  # You can specify multiple ingress and egress blocks to define different rules.
 
 #  Inbound Rules
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow SSH from anywhere,it is a list because it can have multiple CIDR blocks
    description = "SSH access Allowed from anywhere"
    }

    ingress {
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"] # Allow HTTP from anywhere
        description = "HTTP access Allowed from anywhere"
    }

# Outbound Rules
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # -1 means all protocols
    cidr_blocks = ["0.0.0.0/0"]# Allow all outbound traffic
    description = "Allow all outbound traffic"
  }
}

# 4 EC2 Instance Configuration
resource "aws_instance" "my_ec2_instance" {
  ami           = "ami-0f918f7e67a3323f0"  #(ubuntu) Replace with your desired AMI ID
  instance_type = "t2.micro" # Choose the instance type you want
  key_name      = aws_key_pair.my_key.key_name # Reference to the key pair created above
  security_groups = [aws_security_group.my_security_group.name] # Reference to the security group created above
   #it is a list because it can have multiple security groups
   
   # this block is used to configure the root  storage device of the instance
   root_block_device {
    volume_type = "gp2" # General Purpose SSD
    volume_size = 10 # Size in GB

}
  tags = {
    Name = "TWS-TF-Automate-Server" # THis will be the name of the instance
  }
}

