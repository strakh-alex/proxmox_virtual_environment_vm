# Testing Guide for Proxmox VM Module

This document describes how to test the Proxmox VM Terraform module using the native Terraform testing framework.

## Running Tests

### Quick Test

Run all tests with Terraform 1.6.0+:

```bash
terraform test
```

### Specific Test

Run a specific test:

```bash
terraform test -run=basic_module
```

### Verbose Output

Run with detailed output:

```bash
terraform test -verbose
```

## Test Structure

Tests are located in the `tests/` directory:

- `main.tftest.hcl` - Core module tests with assertions
- `fixtures.tf` - Test fixtures (sample configurations)

### Test Coverage

The test suite includes:

1. **Basic Configuration** - Validates minimal module usage
2. **CPU/Memory Configuration** - Tests compute resource allocation
3. **Network Configuration** - Tests static IP and DHCP networking
4. **Storage Configuration** - Tests disk size and SSD settings
5. **Additional Disks** - Tests multi-disk configurations
6. **Cloud-init** - Tests cloud-init integration
7. **Multiple NICs** - Tests multiple network interfaces
8. **Lifecycle Settings** - Tests VM startup configuration

## How Tests Work

Each test:

1. **Runs** - Executes a `terraform plan` with specific variables
2. **Asserts** - Verifies resource properties match expectations
3. **Passes/Fails** - Reports test status

### Example Test Structure

```hcl
run "basic_module" {
  command = plan

  variables {
    proxmox_node    = "test-node"
    vm_name         = "basic-vm"
    vm_id           = 100
    cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"
  }

  assert {
    condition     = proxmox_virtual_environment_vm.cloud_vm.name == "basic-vm"
    error_message = "VM name should be 'basic-vm'"
  }
}
```

## Running Specific Test Groups

### Test All Network Configs

```bash
terraform test -run=".*network.*"
```

### Test All Storage Configs

```bash
terraform test -run=".*storage.*|.*disk.*"
```

## Validation Script

A shell script for comprehensive module validation:

```bash
chmod +x scripts/validate.sh
./scripts/validate.sh
```

This script checks:
- Terraform formatting
- Syntax validation
- Required files
- Documentation completeness
- Variable definitions
- Output definitions
- Cloud-init templates
- Provider requirements
- Input validation rules
- Module resources

## GitHub Actions

Automated tests run on:
- Every push to main/develop
- Every pull request
- Manual workflow dispatch

Test jobs:
- `validate` - Terraform fmt and validate
- `lint` - TFLint checks
- `test-examples` - Example configurations
- `security` - Checkov security scanning
- `docs` - Documentation validation

## Debugging Test Failures

### Show Plan

View the full plan output:

```bash
terraform test -verbose
terraform plan -var-file=tests/fixtures.tf
```

### Check Variable Values

Verify variables are being passed correctly:

```hcl
assert {
  condition     = proxmox_virtual_environment_vm.cloud_vm.vm_id == 100
  error_message = "VM ID is ${proxmox_virtual_environment_vm.cloud_vm.vm_id}, expected 100"
}
```

### Validate Resource Structure

Check resource attributes exist:

```hcl
assert {
  condition     = can(proxmox_virtual_environment_vm.cloud_vm.cpu[0].cores)
  error_message = "CPU configuration missing"
}
```

## Testing Best Practices

1. **One Assertion per Concept** - Each `assert` should test one thing
2. **Clear Error Messages** - Explain what failed and why
3. **Use Fixtures** - Reuse test configurations
4. **Test Defaults** - Verify default values work
5. **Test Edge Cases** - DHCP, empty values, max values

## Adding New Tests

To add a test:

1. Create a new `run` block in `main.tftest.hcl`
2. Set variables for the scenario
3. Add `assert` blocks for expected values
4. Run: `terraform test -run=new_test_name`

Example:

```hcl
run "new_feature_test" {
  command = plan

  variables {
    proxmox_node    = "test-node"
    vm_name         = "new-test"
    vm_id           = 199
    cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"
    # Your variables here
  }

  assert {
    condition     = proxmox_virtual_environment_vm.cloud_vm.name == "new-test"
    error_message = "Test failed"
  }
}
```

## Fixture Usage

Test fixtures in `tests/fixtures.tf` provide:

- Minimal module usage
- Full-featured configuration

Use for manual testing:

```bash
cd tests
terraform init -backend=false
terraform plan
terraform apply
```

## Test Limitations

- Tests use `plan` command (no actual resources created)
- Provider configuration not required
- Tests validate configuration, not actual Proxmox behavior

## Related Commands

```bash
# Format terraform files
terraform fmt -recursive

# Validate syntax
terraform validate

# Run linter
tflint

# Run specific test verbosely
terraform test -run=basic_module -verbose

# List available tests
terraform test -list
```

## Troubleshooting

### "Module not found"

Ensure you're in the module directory:

```bash
cd /path/to/proxmox_virtual_environment_vm
terraform test
```

### "Invalid variable type"

Check variable definitions in the test match the module variables.tf

### "Resource not found"

Verify the resource name matches main.tf

```bash
grep "resource \"proxmox_virtual_environment_vm\"" main.tf
```

## Resources

- [Terraform Testing Documentation](https://developer.hashicorp.com/terraform/language/tests)
- [Terraform 1.6 Release Notes](https://www.hashicorp.com/blog/terraform-1-6-adds-a-test-framework-for-terraform-modules)
- [Proxmox Provider Documentation](https://github.com/bpg/terraform-provider-proxmox)

## Next Steps

1. Run the test suite: `terraform test`
2. Review test results
3. Add tests for new features
4. Check CI/CD pipeline: `.github/workflows/terraform-tests.yml`
