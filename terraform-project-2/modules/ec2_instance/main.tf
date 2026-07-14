


# Creates the IAM role for our EC2 mgmt box. The mgmt box will act as an EKS Administrator Workstation
# We'll leave it as AdministratorAccess for now and tighten security later. 

resource "aws_iam_role" "mgmt_box_role" {
  name = "mgmt_box_role"

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    Project = "Project2"
  }
}


# Determines what the EC2 instance can do (permissions)

resource "aws_iam_role_policy_attachment" "mgmt_box_role_attach" {
  role       = aws_iam_role.mgmt_box_role.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}


# Allows the EC2 instance to use an IAM role. AWS won't let you attach a role directly to an EC2 instance

resource "aws_iam_instance_profile" "mgmt_box_profile" {
  name = "mgmt_box_profile"
  role = aws_iam_role.mgmt_box_role.name
}


# Creates the EC2 general Instance
resource "aws_instance" "general" {
  # AMI - Amazon Machine Image
  # ami = data.aws_ssm_parameter.amazon_linux_2023.value
  ami           = "ami-06067086cf86c58e6"
  instance_type = "t3.micro"


  subnet_id = var.subnet_id
  # Amazon expects a list for the SG. That's why we have it in brackets.
  vpc_security_group_ids = [var.sg_id]

  key_name = var.key_name

  # Attaches the IAM Instance Profile to the EC2 instance
  iam_instance_profile = aws_iam_instance_profile.mgmt_box_profile.name

  tags = {
    Name    = var.name
    Project = "Project2"
  }
}