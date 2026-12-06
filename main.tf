terraform {
  required_version = ">= 1.5"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.6.0"
    }
  }
}

provider "docker" {}

resource "docker_network" "validation" {
  name   = "cis4930-validation"
  driver = "bridge"
}

resource "docker_image" "alpine" {
  name         = "alpine:3.22"
  keep_locally = true
}

resource "docker_container" "web" {
  name  = "web"
  image = "cis4930-validation-web:1"

  networks_advanced {
    name = docker_network.validation.name
  }

  mounts {
    type      = "bind"
    source    = abspath("${path.module}/index.html")
    target    = "/usr/share/nginx/html/index.html"
    read_only = true
  }
}

resource "docker_container" "test_client" {
  name    = "test-client"
  image   = docker_image.alpine.image_id
  command = ["sleep", "infinity"]

  networks_advanced {
    name = docker_network.validation.name
  }
}
