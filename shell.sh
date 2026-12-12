#!/bin/bash

echo "=========================================="
echo "       DEVOPS TOOLS INSTALLER"
echo "=========================================="

# ==========================================
# 1. AWS CLI INSTALLATION
# ==========================================

echo ""
echo "Checking AWS CLI installation..."

if ! command -v aws >/dev/null 2>&1
then
    echo "AWS CLI is not installed."
    echo "Starting installation..."

    ARCH=$(uname -m)

    if [ "$ARCH" = "x86_64" ]; then
        AWS_ARCH="x86_64"
    elif [ "$ARCH" = "aarch64" ]; then
        AWS_ARCH="aarch64"
    else
        echo "Unsupported architecture: $ARCH"
        exit 1
    fi

    sudo apt update
    sudo apt install -y curl unzip

    curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-${AWS_ARCH}.zip" -o awscliv2.zip || exit 1

    unzip -q awscliv2.zip || exit 1

    sudo ./aws/install || exit 1

    rm -rf aws awscliv2.zip

    echo "AWS CLI installation completed."

else
    echo "AWS CLI is already installed."
fi

# Verify AWS CLI
echo ""
echo "Checking AWS CLI version..."
aws --version || exit 1


# ==========================================
# 2. AWS AUTHENTICATION AND S3 CHECK
# ==========================================

echo ""
echo "Checking AWS Identity..."

if aws sts get-caller-identity
then
    echo "AWS authentication successful."

    echo ""
    echo "Checking AWS S3 access..."

    if aws s3 ls
    then
        echo "S3 access successful."
    else
        echo "S3 access failed. Check IAM permissions."
    fi

else
    echo "AWS authentication failed."
    echo "Check credentials using: aws configure"
fi


# ==========================================
# 3. KUBECTL INSTALLATION
# ==========================================

echo ""
echo "Checking kubectl installation..."

if ! command -v kubectl >/dev/null 2>&1
then
    echo "kubectl is not installed."
    echo "Installing kubectl..."

    KUBE_SYSTEM_ARCH=$(dpkg --print-architecture)

    if [ "$KUBE_SYSTEM_ARCH" = "amd64" ]; then
        KUBE_ARCH="amd64"
    elif [ "$KUBE_SYSTEM_ARCH" = "arm64" ]; then
        KUBE_ARCH="arm64"
    else
        echo "Unsupported architecture: $KUBE_SYSTEM_ARCH"
        exit 1
    fi

    KUBE_VERSION=$(curl -fsSL https://dl.k8s.io/release/stable.txt) || exit 1

    curl -fsSLo kubectl "https://dl.k8s.io/release/${KUBE_VERSION}/bin/linux/${KUBE_ARCH}/kubectl" || exit 1

    sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl || exit 1

    rm -f kubectl

    echo "kubectl installation completed."

else
    echo "kubectl is already installed."
fi

# Verify kubectl
kubectl version --client || exit 1


# ==========================================
# 4. DOCKER INSTALLATION
# ==========================================

echo ""
echo "Checking Docker installation..."

if ! command -v docker >/dev/null 2>&1
then
    echo "Docker is not installed."
    echo "Installing Docker..."

    sudo apt update
    sudo apt install -y ca-certificates curl

    sudo install -m 0755 -d /etc/apt/keyrings

    sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
        -o /etc/apt/keyrings/docker.asc || exit 1

    sudo chmod a+r /etc/apt/keyrings/docker.asc

    sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "\${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

    sudo apt update

    sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin || exit 1

    sudo systemctl enable --now docker || exit 1

    echo "Docker installation completed."

else
    echo "Docker is already installed."
fi

# Verify Docker
sudo docker --version
sudo docker info || echo "Docker engine is not running or unavailable."


# ==========================================
# 5. HELM INSTALLATION
# ==========================================

echo ""
echo "Checking Helm installation..."

if ! command -v helm >/dev/null 2>&1
then
    echo "Helm is not installed."
    echo "Installing Helm..."

    curl -fsSL -o get_helm.sh \
        https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4 || exit 1

    chmod 700 get_helm.sh

    ./get_helm.sh || exit 1

    rm -f get_helm.sh

    echo "Helm installation completed."

else
    echo "Helm is already installed."
fi

# Verify Helm
helm version || exit 1


# ==========================================
# 6. TERRAFORM INSTALLATION
# ==========================================

echo ""
echo "Checking Terraform installation..."

if ! command -v terraform >/dev/null 2>&1
then
    echo "Terraform is not installed."
    echo "Installing Terraform..."

    sudo apt-get update

    sudo apt-get install -y gnupg software-properties-common curl wget

    sudo install -m 0755 -d /usr/share/keyrings

    wget -O- https://apt.releases.hashicorp.com/gpg | \
        sudo gpg --dearmor --yes \
        -o /usr/share/keyrings/hashicorp-archive-keyring.gpg || exit 1

    sudo chmod 644 /usr/share/keyrings/hashicorp-archive-keyring.gpg

    echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(. /etc/os-release && echo "$VERSION_CODENAME") main" | \
        sudo tee /etc/apt/sources.list.d/hashicorp.list

    sudo apt-get update

    sudo apt-get install -y terraform || exit 1

    echo "Terraform installation completed."

else
    echo "Terraform is already installed."
fi

# Verify Terraform
terraform version || exit 1


# ==========================================
# 7. step alias 
# ==========================================

echo "checking step pwa"

echo "Step PWA files:"
ls -la

alias t="terraform"
alias k="kubectl"
alias d="docker"
alias h="helm"
alias ll="ls -la"
alias c="clear"
alias p="pwd"
alias v="vim"
alias ..="cd .."

if source ~/.bashrc; then
    echo "Aliases sourced successfully."
then
    p "Aliases configured successfully."
else
    echo "Failed to source aliases."
fi
echo "Aliases configured successfully."

# ==========================================
# 9. ZSH AUTOSUGGESTIONS AND SYNTAX HIGHLIGHTING
# ==========================================

echo ""
echo "Installing Zsh plugins..."

sudo apt update
sudo apt install -y zsh-autosuggestions zsh-syntax-highlighting

# Add plugin configuration only if it is not already present

if ! grep -q "zsh-autosuggestions.zsh" "$HOME/.zshrc"
then
    cat >> "$HOME/.zshrc" <<'EOF'

# ==========================================
# ZSH AUTOSUGGESTIONS
# ==========================================

source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh

EOF
fi

if ! grep -q "zsh-syntax-highlighting.zsh" "$HOME/.zshrc"
then
    cat >> "$HOME/.zshrc" <<'EOF'

# ==========================================
# ZSH SYNTAX HIGHLIGHTING
# ==========================================

source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

EOF
fi

echo "Zsh plugins configured successfully."



# ==========================================
# 9. FINAL SUMMARY
# ==========================================

echo ""
echo "=========================================="
echo "       DEVOPS TOOLS INSTALLATION SUMMARY"
echo "=========================================="

echo "AWS CLI:"
aws --version

echo ""
echo "kubectl:"
kubectl version --client

echo ""
echo "Docker:"
docker --version

echo ""
echo "Helm:"
helm version

echo ""
echo "Terraform:"
terraform version

echo ""
echo "=========================================="
echo "       ALL CHECKS COMPLETED"
echo "=========================================="
