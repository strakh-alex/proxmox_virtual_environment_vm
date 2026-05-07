#!/bin/bash
# Comprehensive Terraform Module Validation Script
# Tests syntax, structure, and best practices
# Usage: ./validate.sh

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
MODULE_DIR="$(dirname "$SCRIPT_DIR")"
EXIT_CODE=0

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test counters
PASS=0
FAIL=0
WARN=0

# Helper functions
print_header() {
    echo -e "${BLUE}=== $1 ===${NC}"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
    ((PASS++))
}

print_error() {
    echo -e "${RED}✗${NC} $1"
    ((FAIL++))
    EXIT_CODE=1
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
    ((WARN++))
}

# Test 1: Terraform Format
print_header "Terraform Format Validation"
echo "Testing terraform fmt..."

if terraform -chdir="$MODULE_DIR" fmt -check -recursive > /dev/null 2>&1; then
    print_success "Terraform formatting is correct"
else
    print_warning "Terraform files need formatting (run: terraform fmt -recursive)"
fi

# Test 2: Terraform Validate
print_header "Terraform Syntax Validation"
echo "Testing module syntax..."

if terraform -chdir="$MODULE_DIR" init -backend=false > /dev/null 2>&1; then
    print_success "Module initialized successfully"
else
    print_error "Failed to initialize module"
fi

if terraform -chdir="$MODULE_DIR" validate > /dev/null 2>&1; then
    print_success "Terraform syntax is valid"
else
    print_error "Terraform syntax validation failed"
    terraform -chdir="$MODULE_DIR" validate
fi

# Test 3: Required Files
print_header "Required Files Check"

required_files=(
    "main.tf"
    "variables.tf"
    "outputs.tf"
    "versions.tf"
    "cloud-init/user-data.tpl"
    "cloud-init/network-config.yaml"
    "README.md"
    "QUICKSTART.md"
)

for file in "${required_files[@]}"; do
    if [ -f "$MODULE_DIR/$file" ]; then
        print_success "Found $file"
    else
        print_error "Missing required file: $file"
    fi
done

# Test 4: Example Files
print_header "Example Files Check"

example_files=(
    "examples/simple.tf"
    "examples/advanced.tf"
    "examples/kubernetes-cluster.tf"
    "examples/README.md"
)

for file in "${example_files[@]}"; do
    if [ -f "$MODULE_DIR/$file" ]; then
        print_success "Found $file"
    else
        print_error "Missing example file: $file"
    fi
done

# Test 5: Variables Documentation
print_header "Variables Documentation"

if grep -q "variable \"proxmox_node\"" "$MODULE_DIR/variables.tf"; then
    print_success "Required variable: proxmox_node"
else
    print_error "Missing variable: proxmox_node"
fi

if grep -q "variable \"vm_name\"" "$MODULE_DIR/variables.tf"; then
    print_success "Required variable: vm_name"
else
    print_error "Missing variable: vm_name"
fi

if grep -q "variable \"vm_id\"" "$MODULE_DIR/variables.tf"; then
    print_success "Required variable: vm_id"
else
    print_error "Missing variable: vm_id"
fi

if grep -q "variable \"cloud_image_url\"" "$MODULE_DIR/variables.tf"; then
    print_success "Required variable: cloud_image_url"
else
    print_error "Missing variable: cloud_image_url"
fi

# Test 6: Outputs Documentation
print_header "Outputs Documentation"

if grep -q "output \"vm_id\"" "$MODULE_DIR/outputs.tf"; then
    print_success "Output defined: vm_id"
else
    print_error "Missing output: vm_id"
fi

if grep -q "output \"ipv4_address\"" "$MODULE_DIR/outputs.tf"; then
    print_success "Output defined: ipv4_address"
else
    print_error "Missing output: ipv4_address"
fi

if grep -q "output \"ssh_connection_string\"" "$MODULE_DIR/outputs.tf"; then
    print_success "Output defined: ssh_connection_string"
else
    print_error "Missing output: ssh_connection_string"
fi

# Test 7: Cloud-init Template
print_header "Cloud-init Template Validation"

if grep -q "#cloud-config" "$MODULE_DIR/cloud-init/user-data.tpl"; then
    print_success "Cloud-init template has cloud-config header"
else
    print_error "Cloud-init template missing cloud-config header"
fi

if grep -q "hostname:" "$MODULE_DIR/cloud-init/user-data.tpl"; then
    print_success "Cloud-init template has hostname configuration"
else
    print_error "Cloud-init template missing hostname configuration"
fi

if grep -q "users:" "$MODULE_DIR/cloud-init/user-data.tpl"; then
    print_success "Cloud-init template has users configuration"
else
    print_error "Cloud-init template missing users configuration"
fi

if grep -q "packages:" "$MODULE_DIR/cloud-init/user-data.tpl"; then
    print_success "Cloud-init template has packages configuration"
else
    print_warning "Cloud-init template may be missing packages configuration"
fi

# Test 8: Provider Requirements
print_header "Provider Requirements"

if grep -q "bpg/proxmox" "$MODULE_DIR/versions.tf"; then
    print_success "Proxmox provider specified"
else
    print_error "Proxmox provider not specified"
fi

if grep -q "hashicorp/http" "$MODULE_DIR/versions.tf"; then
    print_success "HTTP provider specified"
else
    print_error "HTTP provider not specified"
fi

if grep -q "hashicorp/local" "$MODULE_DIR/versions.tf"; then
    print_success "Local provider specified"
else
    print_error "Local provider not specified"
fi

# Test 9: Input Validation
print_header "Input Validation Rules"

if grep -q "validation {" "$MODULE_DIR/variables.tf"; then
    print_success "Input validation rules present"
else
    print_warning "No input validation rules found"
fi

if grep -q "vm_id >= 100" "$MODULE_DIR/variables.tf"; then
    print_success "VM ID range validation present"
else
    print_warning "VM ID range validation may be missing"
fi

# Test 10: Module Resource
print_header "Module Resource Definition"

if grep -q "resource \"proxmox_virtual_environment_vm\"" "$MODULE_DIR/main.tf"; then
    print_success "VM resource defined"
else
    print_error "VM resource not defined in main.tf"
fi

if grep -q "cpu {" "$MODULE_DIR/main.tf"; then
    print_success "CPU configuration defined"
else
    print_error "CPU configuration not defined"
fi

if grep -q "memory {" "$MODULE_DIR/main.tf"; then
    print_success "Memory configuration defined"
else
    print_error "Memory configuration not defined"
fi

if grep -q "network_device" "$MODULE_DIR/main.tf"; then
    print_success "Network device configuration defined"
else
    print_error "Network device configuration not defined"
fi

if grep -q "disk {" "$MODULE_DIR/main.tf"; then
    print_success "Disk configuration defined"
else
    print_error "Disk configuration not defined"
fi

# Test 11: Documentation Check
print_header "Documentation Quality"

if [ -f "$MODULE_DIR/README.md" ] && [ -s "$MODULE_DIR/README.md" ]; then
    lines=$(wc -l < "$MODULE_DIR/README.md")
    if [ "$lines" -gt 50 ]; then
        print_success "README.md is comprehensive ($lines lines)"
    else
        print_warning "README.md may be too brief ($lines lines)"
    fi
else
    print_error "README.md missing or empty"
fi

if grep -q "module \"" "$MODULE_DIR/README.md"; then
    print_success "README has usage examples"
else
    print_warning "README may be missing usage examples"
fi

# Test 12: Example Syntax
print_header "Example Configuration Syntax"

for example in examples/*.tf; do
    if [ -f "$example" ]; then
        name=$(basename "$example")
        # Try to validate the example
        if terraform -chdir="$(dirname "$example")" fmt -check "$name" > /dev/null 2>&1; then
            print_success "Example $name has valid syntax"
        else
            print_warning "Example $name may have formatting issues"
        fi
    fi
done

# Test 13: File Permissions
print_header "File Permissions"

if [ -x "$SCRIPT_DIR/validate.sh" ]; then
    print_success "validate.sh is executable"
else
    print_warning "validate.sh should be executable (run: chmod +x)"
fi

# Test 14: .gitignore
print_header "Git Configuration"

if [ -f "$MODULE_DIR/.gitignore" ]; then
    print_success ".gitignore file exists"
    
    if grep -q "*.tfstate" "$MODULE_DIR/.gitignore"; then
        print_success ".gitignore ignores terraform state files"
    else
        print_warning ".gitignore may not ignore state files"
    fi
else
    print_warning ".gitignore file missing"
fi

# Summary
echo ""
print_header "Test Summary"
echo -e "${GREEN}Passed: $PASS${NC}"
echo -e "${RED}Failed: $FAIL${NC}"
echo -e "${YELLOW}Warnings: $WARN${NC}"

if [ $FAIL -eq 0 ]; then
    echo -e "${GREEN}✓ All tests passed!${NC}"
else
    echo -e "${RED}✗ Some tests failed${NC}"
fi

exit $EXIT_CODE
