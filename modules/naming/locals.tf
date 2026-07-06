locals {
  prefix = "${var.org}-${var.workload}-${var.environment}"

  standard_tags = merge(
    {
      "cost-center"     = var.cost_center
      "environment"     = var.environment
      "owner"           = var.owner
      "platform-domain" = var.platform_domain
      "finops-tier"     = var.finops_tier
      "managed-by"      = "terraform"
      "portfolio-repo"  = "finops-platform-landing-zone"
    },
    var.extra_tags,
  )
}
