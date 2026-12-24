packer {
  required_plugins {
    amazon = {
      version = ">= 1.8.1"
      source  = "github.com/hashicorp/amazon"
    }
  }
}

data "amazon-ami" "ubuntu" {
  region      = "eu-central-1"
  most_recent = true
  owners      = ["099720109477"]
  filters = {
    name                = "ubuntu/images/hvm-ssd*/ubuntu-resolute-26.04-amd64-server-*"
    root-device-type    = "ebs"
    virtualization-type = "hvm"
  }
}

source "amazon-ebs" "ubuntu" {
  ami_name        = "vervium-cloud-ai-${uuidv4()}"
  ami_description = "Vervium CloudAI on Ubuntu"
  instance_type   = "t3.micro"
  region          = "eu-central-1"
  source_ami      = data.amazon-ami.ubuntu.id
  ssh_username    = "ubuntu"
}

build {
  sources = ["source.amazon-ebs.ubuntu"]

  # Prepare a writable upload directory on the temporary EC2 instance.
  provisioner "shell" {
    inline = ["mkdir -p /tmp/app"]
  }

  # Run Packer from the app folder; copy its contents, including the service file.
  provisioner "file" {
    source      = "./"
    destination = "/tmp/app/"
  }

  provisioner "shell" {
    inline = [
      "set -eu",
      "sudo useradd -m -s /bin/bash app-user",
      "sudo mkdir -p /home/app-user/app",
      "sudo cp -a /tmp/app/. /home/app-user/app/",
      "sudo chown -R app-user:app-user /home/app-user/app",
      "sudo -u app-user -H bash -lc 'cd /home/app-user/app && bash ./install-dependencies.sh'",
      "sudo install -o root -g root -m 0644 /home/app-user/app/vervium-cloud-ai.service /etc/systemd/system/vervium-cloud-ai.service",
      "sudo systemctl daemon-reload",
      "sudo systemctl enable vervium-cloud-ai.service"
    ]
  }
}
