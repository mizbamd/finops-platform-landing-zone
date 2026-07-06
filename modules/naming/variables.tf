variable "org" {
  type        = string
  description = "Organization slug (e.g. retail-platform)."
}

variable "workload" {
  type        = string
  description = "Workload slug (e.g. merchandising-keystone)."
}

variable "environment" {
  type        = string
  description = "Environment name: dev, stage, prod."
}

variable "cost_center" {
  type        = string
  description = "FinOps cost allocation center — required on every resource."
}

variable "owner" {
  type        = string
  description = "Team or DL owning the platform slice."
}

variable "platform_domain" {
  type        = string
  description = "Domain tag: merchandising, supply-chain, analytics, data-ai."
}

variable "finops_tier" {
  type        = string
  description = "FinOps tier: tier-0-critical, tier-1-standard, tier-2-lab."
}

variable "extra_tags" {
  type        = map(string)
  default     = {}
  description = "Optional additional tags merged into the standard set."
}
