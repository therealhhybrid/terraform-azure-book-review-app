# 📚 Book Review App - Azure 3-Tier Infrastructure

## 🚀 Project Overview

This project demonstrates a **production-ready 3-tier web application** deployed on Microsoft Azure using **Infrastructure as Code (IaC)** with Terraform. The architecture follows cloud best practices for security, scalability, and high availability.

![Architecture Diagram](docs/architecture-diagram.png) *Add your architecture diagram here*

### 🏗️ Architecture

The infrastructure is designed with clear separation of concerns:

| Tier | Technology | Deployment | Access |
|------|------------|------------|--------|
| **Presentation** | Next.js Frontend | Ubuntu VM (Public Subnet) | Internet-facing via Public IP |
| **Application** | Node.js/Express Backend | Ubuntu VM (Application Subnet) | Internal only |
| **Data** | Azure MySQL Flexible Server | Private Subnet | Private endpoint |

### ✨ Key Features

- **Infrastructure as Code**: Complete Azure infrastructure provisioned with Terraform
- **Network Security**: Segmented VNet with NSG rules controlling traffic between tiers
- **High Availability**: Resources distributed for fault tolerance
- **Secure Database**: Azure MySQL with private endpoint, no public access
- **Full-Stack Application**: Next.js frontend with Node.js backend API
- **JWT Authentication**: Secure user registration and login
- **Review System**: Authenticated users can submit book reviews

## 🛠️ Infrastructure Components

### ☁️ Azure Resources



📦 Resource Group: rg-bookreview-{suffix}
├── 🌐 Virtual Network: 10.0.0.0/16
│ ├── 🖥️ Public Subnet: 10.0.1.0/24 (Frontend VMs)
│ ├── 🔧 App Subnet: 10.0.2.0/24 (Backend VMs)
│ └── 🗄️ Data Subnet: 10.0.3.0/24 (MySQL Private Endpoint)
├── 🖥️ Frontend VM (Ubuntu 20.04)
├── 🖥️ Backend VM (Ubuntu 20.04)
├── 🔒 Network Security Groups (per subnet)
├── 🗃️ MySQL Flexible Server
├── 📊 Application Insights (Monitoring)
└── 📈 Log Analytics Workspace



### 🔐 Security Features

- **Network Isolation**: Backend and database tiers have no public IPs
- **NSG Rules**: Strict inbound/outbound rules between tiers
- **Private Endpoint**: MySQL accessible only from backend subnet
- **JWT Authentication**: Secure API access
- **SSL/TLS**: Encrypted database connections

## 📋 Prerequisites

Before deploying, ensure you have:

- [Azure Subscription](https://azure.microsoft.com/free/)
- [Terraform](https://www.terraform.io/downloads) (v1.5+)
- [Azure CLI](https://docs.microsoft.com/cli/azure/install-azure-cli)
- [Git](https://git-scm.com/)
- [Node.js](https://nodejs.org/) (v18+) for local development

## 🚀 Deployment Instructions

### 1. Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/book-review-app.git
cd book-review-app

### 2. Configure Azure Authentica
az login
# Set your subscription
az account set --subscription "your-subscription-id"

3. Deploy Infrastructure with Terraform
cd terraform

# Initialize Terraform
terraform init

# Review the plan
terraform plan -var="admin_password=YourPassword123!"

# Apply the infrastructure
terraform apply -var="admin_password=YourPassword123!" -auto-approve




4. Configure and Deploy the Application
cd ../backend
cp .env.example .env
# Edit .env with your Azure MySQL credentials
npm install
npm run migrate  # Run database migrations
npm start        # Start the backend server


Frontend Setup
cd ../frontend
cp .env.example .env.local
# Edit .env.local with your backend API URL
npm install
npm run build
npm start


5. Access Your Application
Once deployed, access your application at:

http://<frontend-vm-public-ip>


🧪 Testing the Application
Register a new account at /register

Log in with your credentials

Browse books on the home page

Submit reviews on book detail pages

Verify data persistence by logging out and back in


📊 Monitoring & Operations
View Logs

# Connect to VMs via Azure CLI
az vm run-command invoke -g rg-bookreview-{suffix} -n frontend-vm \
  --command-id RunShellScript --scripts "sudo tail -f /var/log/nginx/access.log"



🧹 Clean Up Resources
To avoid ongoing charges, destroy the infrastructure when not needed:

cd terraform
terraform destroy -var="admin_password=YourPassword123!"


📁 Project Structure
book-review-app/
├── 📂 terraform/
│   ├── main.tf              # Main Terraform configuration
│   ├── variables.tf          # Input variables
│   ├── outputs.tf            # Output values
│   ├── network.tf            # VNet and subnet definitions
│   ├── compute.tf            # VM configurations
│   ├── database.tf           # MySQL Flexible Server
│   ├── monitoring.tf         # App Insights & Log Analytics
│   └── terraform.tfvars      # Variable values (gitignored)
├── 📂 backend/
│   ├── src/
│   ├── package.json
│   ├── server.js
│   └── .env.example
├── 📂 frontend/
│   ├── src/
│   ├── package.json
│   └── .env.example
├── 📂 docs/                   # Documentation images
├── .gitignore
└── README.md
