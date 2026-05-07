# TFLint Configuration
# Run with: tflint

tflint {
  required_version = ">= 0.45"
}

# Terraform version compatibility
terraform {
  required_version = ">= 1.0"
}

# Rules to enable/disable
rule "terraform_required_version" {
  enabled = true
}

rule "terraform_required_providers" {
  enabled = true
}

rule "terraform_documented_variables" {
  enabled = true
}

rule "terraform_documented_outputs" {
  enabled = true
}

rule "terraform_comment_syntax" {
  enabled = true
}

rule "terraform_naming_convention" {
  enabled = true
  
  variable {
    format = "snake_case"
  }
  
  locals {
    format = "snake_case"
  }
  
  output {
    format = "snake_case"
  }
  
  resource {
    format = "snake_case"
  }
  
  module {
    format = "snake_case"
  }
}

rule "terraform_required_attributes" {
  enabled = true
  attributes = ["description"]
}

rule "terraform_module_pinned_source" {
  enabled = true
}

# Ignore certain rules for this module
rule "terraform_unused_declarations" {
  enabled = false
}
