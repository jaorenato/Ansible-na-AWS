# 1. Configuração do Provider
provider "aws" { 
 region = "us-east-1"
}

# 2. Busca pela AMI do Debian 12 (Oficial)
data "aws_ami" "debian_12" { 
 most_recent = true 
 owners = ["136693071363"] 
 filter { 
   name = "name" 
   values = ["debian-12-amd64-*"] 
 }
}

# 3. Busca pela AMI do RHEL 9 (Oficial)
data "aws_ami" "rhel_9" { 
 most_recent = true 
 owners = ["309956199498"] 
 filter { 
   name = "name" 
   values = ["RHEL-9.2.0_HVM-*-x86_64-*"] 
 }
}

# 4. Criar Security Group (SSH Aberto)
resource "aws_security_group" "ssh_access" { 
 name = "aula06-ansible" 
 description = "Permitir SSH para aula de Ansible"
 # REGRA 1: Permite qualquer um acessar as instâncias via SSH 
 ingress { 
   from_port = 22 
   to_port = 22 
   protocol = "tcp" 
   cidr_blocks = ["0.0.0.0/0"] 
 # REGRA 2: Permite que as máquinas falem entre si (Interno)
 # Isso permite que o nóde de controle (se estiver neste SG) acesse os Hosts
 ingress {
   from_port = 0
   to_port = 0
   protocol = "-1"   # Todos os protocolos
   self = true       # FUNDAMENTAL: permite tráfego entre instâncias do MESMO grupo
 }
 } 
 
 egress { 
   from_port = 0 
   to_port = 0 
   protocol = "-1" 
   cidr_blocks = ["0.0.0.0/0"] 
 }
}

# 5. Instância 1: host01 (Debian 12)
resource "aws_instance" "host01" { 
 ami = data.aws_ami.debian_12.id 
 instance_type = "t2.micro" 
 key_name = "aula06-key" 
 vpc_security_group_ids = [aws_security_group.ssh_access.id] 
 tags = { Name = "host01-debian" }
}

# 6. Instância 2: host02 (RHEL 9)
resource "aws_instance" "host02" { 
 ami = data.aws_ami.rhel_9.id 
 instance_type = "t2.micro" 
 key_name = "aula06-key" 
 vpc_security_group_ids = [aws_security_group.ssh_access.id] 
 tags = { Name = "host02-rhel" }
} 

# 7. Nó de controle
resource "aws_instance" "no_controle" { 
 ami = "ami-0440d3b780d96b29d" 
 instance_type = "t2.micro" 
 key_name = "aula06-key" 
 vpc_security_group_ids = [aws_security_group.ssh_access.id]
 tags = { Name = "no-controle-ansible" }
} 

# 8. Outputs para facilitar o inventário do Ansible
output "ip_host01_debian" { value = aws_instance.host01.private_ip }
output "ip_host02_rhel" { value = aws_instance.host02.private_ip }
output "ip_no_controle" { value = aws_instance.no_controle.private_ip }
