data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

# --- BLUE/GREEN (Thursday, Slide 03) ---
# Two target groups, one ALB listener. The listener's default_action points
# at whichever target group is "active". Flipping var.active_color and
# re-applying moves the listener — that's the "router flips a switch" moment.
resource "aws_lb_target_group" "blue" {
  name     = "week9-${var.environment}-blue-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/health"
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

resource "aws_lb_target_group" "green" {
  name     = "week9-${var.environment}-green-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/health"
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

resource "aws_lb" "app" {
  name               = "week9-${var.environment}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.security_group]
  subnets            = var.subnet_ids
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = var.active_color == "blue" ? aws_lb_target_group.blue.arn : aws_lb_target_group.green.arn
  }
}

resource "aws_launch_template" "blue" {
  name_prefix   = "week9-${var.environment}-blue-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type

  network_interfaces {
    security_groups = [var.security_group]
  }

  user_data = base64encode(templatefile("${path.module}/user_data.sh.tpl", { color = "blue" }))
}

resource "aws_launch_template" "green" {
  name_prefix   = "week9-${var.environment}-green-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type

  network_interfaces {
    security_groups = [var.security_group]
  }

  user_data = base64encode(templatefile("${path.module}/user_data.sh.tpl", { color = "green" }))
}

resource "aws_autoscaling_group" "blue" {
  name                = "week9-${var.environment}-blue-asg"
  vpc_zone_identifier = var.subnet_ids
  target_group_arns   = [aws_lb_target_group.blue.arn]
  min_size            = 1
  max_size            = 2
  desired_capacity    = 1

  launch_template {
    id      = aws_launch_template.blue.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "week9-${var.environment}-blue"
    propagate_at_launch = true
  }
}

resource "aws_autoscaling_group" "green" {
  name                = "week9-${var.environment}-green-asg"
  vpc_zone_identifier = var.subnet_ids
  target_group_arns   = [aws_lb_target_group.green.arn]
  min_size            = 0
  max_size            = 2
  desired_capacity    = 0 # scaled up only when cutting a new Green release

  launch_template {
    id      = aws_launch_template.green.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "week9-${var.environment}-green"
    propagate_at_launch = true
  }
}
