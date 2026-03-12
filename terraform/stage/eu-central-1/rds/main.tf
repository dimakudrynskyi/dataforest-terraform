module "postgresql" {
  source  = "terraform-aws-modules/security-group/aws//modules/postgresql"
  version = "5.3.0"

  name        = "${var.project_name}-${var.environment}-rds-sg"
  description = "PostgreSQL security group for ${var.project_name}-${var.environment}-rds"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_id

  auto_ingress_with_self = []
  ingress_cidr_blocks    = var.ingress_cidr_blocks

  tags = {
    Service      = "VPC"
    ServiceGroup = "Security"
  }
}

module "rds" {
  source  = "terraform-aws-modules/rds/aws"
  version = "7.1.0"

  identifier = "${var.project_name}-${var.environment}-rds"

  engine               = "postgres"
  engine_version       = "17.5"
  family               = "postgres17"
  major_engine_version = "17"
  instance_class       = var.db_instance_class

  allocated_storage     = 20
  max_allocated_storage = 50

  db_name                     = var.db_name
  username                    = var.db_username
  password_wo                 = var.db_password
  password_wo_version         = 1
  manage_master_user_password = false
  port                        = 5432

  multi_az               = false
  create_db_subnet_group = true
  subnet_ids             = data.terraform_remote_state.vpc.outputs.private_subnet_ids
  vpc_security_group_ids = [module.postgresql.security_group_id]

  backup_retention_period = 7
  maintenance_window      = "Tue:00:00-Tue:03:00"
  backup_window           = "03:00-06:00"
  skip_final_snapshot     = true
  deletion_protection     = false

  performance_insights_enabled          = true
  performance_insights_retention_period = 7
  create_monitoring_role                = false

  tags = {
    Name          = "${var.project_name}-${var.environment}-rds"
    Service       = "RDS"
    Environment   = var.environment
    ProvisionedBy = "Terraform"
    Project       = var.project_name
  }
}
