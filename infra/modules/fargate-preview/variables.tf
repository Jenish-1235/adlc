variable "prefix" {
  type        = string
  description = "The devbox's agent prefix, `<hostname>-<owner>-agent`: names the shared cluster, image repository, log group and task role the devbox made for previews."
}

variable "name" {
  type        = string
  description = "The preview's name, unique on the devbox (caves uses the agent's id). It is also the value of the `caves:preview` tag, which is what may be removed."

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,30}$", var.name))
    error_message = "name is 1 to 31 lowercase letters, digits and hyphens, starting with a letter or digit."
  }
}

variable "image" {
  type        = string
  description = "The container image to run, by digest (`<repository>@sha256:…`) so that each deploy is a new task definition."
}

variable "port" {
  type        = number
  description = "The port the container listens on, on 0.0.0.0."

  validation {
    condition     = var.port >= 1 && var.port <= 65535 && floor(var.port) == var.port
    error_message = "port is a whole number from 1 to 65535."
  }
}

variable "allowed_cidr" {
  type        = string
  description = "The only addresses that may reach the port: the devbox's public address as a /32, which proxies the preview on the tailnet."

  validation {
    condition     = can(cidrhost(var.allowed_cidr, 0)) && !contains(["0.0.0.0/0", "::/0"], var.allowed_cidr)
    error_message = "allowed_cidr is one address range, never the whole internet."
  }
}

variable "cpu" {
  type        = number
  description = "Fargate CPU units: 256 is a quarter of a vCPU, the cheapest."
  default     = 256
}

variable "memory" {
  type        = number
  description = "Memory in MiB; 512 is the least Fargate gives a quarter vCPU."
  default     = 512
}

variable "environment" {
  type        = map(string)
  description = "Environment variables for the container. Never secrets: they are readable in the task definition."
  default     = {}
}

variable "tags" {
  type        = map(string)
  description = "More tags for everything here, such as `caves:agent` and `caves:owner`. `caves:devbox` and `caves:preview` are always set."
  default     = {}
}
