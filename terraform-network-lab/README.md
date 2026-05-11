# Terraform Network Lab

This lab builds a small AWS network for a data platform style environment in `us-east-1`. It creates a VPC, public and private subnets, routing, a NAT Gateway, security groups, and VPC endpoints for S3, DynamoDB, and Secrets Manager.

The active Terraform root module is:

```text
terraform-network-lab/environments
```

## Architecture Diagram

```mermaid
flowchart TB
  internet[Internet]

  subgraph aws[AWS us-east-1]
    subgraph vpc[VPC: data-platform-vpc<br/>10.0.0.0/16]
      igw[Internet Gateway]

      subgraph public[Public subnet us-east-1a<br/>10.0.1.0/24]
        nat[NAT Gateway<br/>Elastic IP]
      end

      subgraph private_a[Private subnet us-east-1a<br/>10.0.2.0/24]
        compute_a[Private compute tier]
      end

      subgraph private_b[Private subnet us-east-1b<br/>10.0.3.0/24]
        compute_b[Private compute tier]
      end

      public_rt[Public route table<br/>0.0.0.0/0 to IGW]
      private_rt[Private route table<br/>0.0.0.0/0 to NAT]

      s3_ep[S3 Gateway Endpoint]
      ddb_ep[DynamoDB Gateway Endpoint]
      sm_ep[Secrets Manager Interface Endpoint]

      sg_public[public-nat-sg]
      sg_compute[private-compute-sg]
      sg_db[private-db-sg]
    end
  end

  internet --> igw
  igw --> public_rt
  public_rt --> public
  public --> nat
  private_a --> private_rt
  private_b --> private_rt
  private_rt --> nat
  private_rt --> s3_ep
  private_rt --> ddb_ep
  private_a --> sm_ep
  private_b --> sm_ep

  sg_public --> sg_compute
  sg_compute --> sg_db
```

## Module Structure

```text
terraform-network-lab/
  environments/
    main.tf              # Composes all network modules
    providers.tf         # AWS provider and default tags
    variables.tf         # Environment-level variables
    terraform.tfvars     # Values for aws_region, environment, project_name
    version.tf           # Terraform and provider constraints
    discovery.tf         # Data sources for existing AWS resources
    outputs.tf           # IDs and endpoint outputs

  modules/
    vpc/                 # VPC with DNS support and hostnames enabled
    subnet/              # Reusable subnet module
    internet-gateway/    # Internet Gateway attached to the VPC
    nat-gateway/         # Elastic IP and NAT Gateway
    route-table/         # Route table, default route, subnet associations
    security-group/      # Security group with dynamic ingress rules
    vpc-endpoint/        # Gateway and Interface VPC endpoints
```

## Deployment Flow

Run commands from the environment directory:

```powershell
cd terraform-network-lab/environments
```

Initialize Terraform:

```powershell
terraform init
```

Format and validate:

```powershell
terraform fmt -recursive
terraform validate
```

Review the plan:

```powershell
terraform plan
```

Apply the infrastructure:

```powershell
terraform apply
```

Expected major resources:

- `data-platform-vpc`
- `public-subnet-1a`
- `private-subnet-1a`
- `private-subnet-1b`
- `data-platform-igw`
- `data-platform-nat`
- `public-route-table`
- `private-route-table`
- `public-nat-sg`
- `private-compute-sg`
- `private-db-sg`
- S3, DynamoDB, and Secrets Manager VPC endpoints

## Teardown Flow

For a full cleanup:

```powershell
terraform destroy
```

Targeted teardown is useful while testing, but use it carefully because it can leave dependent resources behind. Example for only the NAT Gateway module:

```powershell
terraform destroy -target='module.nat_gateway'
```

Recommended teardown order for manual or targeted cleanup:

1. Destroy VPC endpoints.
2. Destroy security groups.
3. Destroy route table routes and associations.
4. Destroy NAT Gateway and Elastic IP.
5. Destroy Internet Gateway.
6. Destroy subnets.
7. Destroy the VPC.

Terraform normally handles dependency order during a full `terraform destroy`.

## Cost Notes

Resources with likely cost:

- NAT Gateway: hourly charge plus data processing. This is usually the most expensive resource in this lab.
- Elastic IP: may cost money when allocated and not attached, or depending on current AWS public IPv4 pricing.
- Secrets Manager Interface Endpoint: hourly charge per Availability Zone plus data processing.
- Data transfer: NAT Gateway and endpoint traffic can add usage-based charges.

Resources with no direct hourly cost in most cases:

- VPC
- Subnets
- Route tables
- Internet Gateway
- Security groups
- S3 Gateway Endpoint
- DynamoDB Gateway Endpoint

To reduce cost during practice, destroy the lab when you are done:

```powershell
terraform destroy
```

## Security Model

Network layout:

- The public subnet has a route to the Internet Gateway.
- Private subnets do not route directly to the Internet Gateway.
- Private subnet outbound internet access goes through the NAT Gateway.
- S3 and DynamoDB traffic from private route tables can use Gateway Endpoints instead of the NAT Gateway.
- Secrets Manager access uses an Interface Endpoint with private DNS enabled.

Security groups:

- `public-nat-sg` allows inbound HTTPS from `0.0.0.0/0`.
- `private-compute-sg` allows all traffic from itself.
- `private-compute-sg` allows all traffic from `public-nat-sg`.
- `private-db-sg` allows MySQL `3306` and PostgreSQL `5432` from `private-compute-sg`.
- All security groups allow outbound traffic to `0.0.0.0/0`.

Important notes:

- NAT Gateways do not attach security groups. The `public-nat-sg` is available for public-tier resources, not for the NAT Gateway itself.
- No EC2 instances, databases, or application workloads are created by this lab.
- The security groups prepare network boundaries for future compute and database resources.
- The current model is a lab-friendly baseline, not a production least-privilege design.

## State

This lab currently uses local Terraform state unless a backend is added. The local state file is created under:

```text
terraform-network-lab/environments/terraform.tfstate
```

For team use, configure a remote backend such as S3 with locking before sharing or collaborating on the same infrastructure.
