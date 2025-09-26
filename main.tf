# ------------------------------------------------------
# EC2 Instances
# ------------------------------------------------------

resource "aws_instance" "webserver1" {
  ami                      = var.ami_id_1
  instance_type            = var.instance_type
  subnet_id                = var.subnet1_id
  vpc_security_group_ids  = [aws_security_group.sg1.id]
  user_data                = base64encode(file("${path.module}/userdata.sh")) 

  tags = {
    name = "webserver1"
  }
}

resource "aws_instance" "webserver2" {
  ami                      = var.ami_id_2
  instance_type            = var.instance_type
  subnet_id                = var.subnet2_id
  vpc_security_group_ids  =[aws_security_group.sg2.id]
  user_data                = base64encode(file("${path.module}/userdata.sh")) 

  tags = {
    name = "webserver1"
  }
}

resource "aws_security_group" "sg1" {
  name    = "sg_webserver1"
  vpc_id  =var.vpc_id

  ingress {
    description  = "HTTP from vpc"
    from_port    = 80
    to_port      = 80
    protocol     = "tcp"
    cidr_blocks  = ["0.0.0.0/0"]
  }
  ingress {
    description  = "SSH"
    from_port    = 22
    to_port      = 22
    protocol     = "tcp"
    cidr_blocks  = ["0.0.0.0/0"]

  }

  egress {
    from_port    = 80
    to_port      = 80  
    protocol     = "tcp"
    cidr_blocks  = ["0.0.0.0/0"]
  }

  tags = {
    Name  = "webserver1"
  }
} 

resource "aws_security_group" "sg2" {
  name    = "sg_webserver2"
  vpc_id  =var.vpc_id

  ingress {
    description  = "HTTP from vpc"
    from_port    = 80
    to_port      = 80
    protocol     = "tcp"
    cidr_blocks  = ["0.0.0.0/0"]
  }
  ingress {
    description  = "SSH"
    from_port    = 22
    to_port      = 22
    protocol     = "tcp"
    cidr_blocks   = ["0.0.0.0/0"]

  }

  egress {
    from_port    = 80
    to_port      = 80  
    protocol     = "tcp"
    cidr_blocks   = ["0.0.0.0/0"]
  }

  tags = {
    Name  = "webserver2"
  }
} 

# ------------------------------------------------------
# S3 Bucket
# ------------------------------------------------------

resource "aws_s3_bucket" "example" {
  bucket = "poc98765"
}

# ------------------------------------------------------
# Create ALB
# ------------------------------------------------------

resource "aws_lb" "myalb" {
  name              = "poc-alb"
  internal          = false
  load_balancer_type = "application"

  security_groups = [aws_security_group.sg1.id] 
  subnets         = [var.subnet1_id, var.subnet2_id]

  tags = {
    name = "web"
  }
}

#Target Group creation

resource "aws_lb_target_group" "tg" {
  name     = "poc-tg"
  protocol = "HTTP"
  port     = 80
  vpc_id   = var.vpc_id

  health_check {
    path  = "/"
    port  = "traffic-port"
  }
}

resource "aws_lb_target_group_attachment" "attach1" {
  target_group_arn   = aws_lb_target_group.tg.arn
  target_id          = aws_instance.webserver1.id
  port               = 80
}

resource "aws_lb_target_group_attachment" "attach2" {
  target_group_arn   = aws_lb_target_group.tg.arn
  target_id          = aws_instance.webserver2.id
  port               = 80
}

resource "aws_lb_listener" "listener" {
  load_balancer_arn   = aws_lb.myalb.arn
  port                = 80
  protocol            = "HTTP"

  default_action {
  target_group_arn    = aws_lb_target_group.tg.arn
  type                = "forward"
 }
}

output "loadbalancerdns" {
   value   = "aws_lb.myalb.dns_name"
}
