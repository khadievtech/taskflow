# variables.tf -- объявление ВСЕХ переменных, которые использует конфигурация.
# Реальные значения задаются в terraform.tfvars (публичные) и
# terraform.tfvars.secret (приватные, в .gitignore) -- ни одного значения
# не зашито прямо в этом файле.

variable "proxmox_endpoint" {
  description = "URL API Proxmox, например https://192.168.50.155:8006/"
  type        = string
}

variable "proxmox_api_token" {
  description = "API-токен в формате 'user@realm!token-id=secret-value'"
  type        = string
  sensitive   = true
}

variable "proxmox_node" {
  description = "Имя узла Proxmox, на котором создаются VM (видно в дереве интерфейса, обычно 'pve')"
  type        = string
  default     = "pve"
}

variable "template_name" {
  description = "Имя cloud-init шаблона, из которого клонируются VM"
  type        = string
  default     = "ubuntu-24-04-template"
}

variable "network_bridge" {
  description = "Имя сетевого моста Proxmox"
  type        = string
  default     = "vmbr0"
}

variable "network_gateway" {
  description = "Адрес шлюза локальной сети (обычно адрес самого роутера)"
  type        = string
  default     = "192.168.50.1"
}

variable "ssh_public_key" {
  description = <<-EOT
    Публичный SSH-ключ для доступа к VM -- НЕ приватный. Приватный ключ
    остаётся только на вашем Mac, публичный передаётся через cloud-init
    внутрь каждой VM при клонировании.
  EOT
  type = string
}

# Описание узлов кластера -- список объектов, а не отдельные переменные
# на каждый узел. Добавить четвёртый worker означает добавить один элемент
# в этот список, а не копировать блок resource в main.tf (см. count/for_each там).
variable "nodes" {
  description = "Список виртуальных машин для будущего Kubernetes-кластера"
  type = list(object({
    name    = string
    role    = string # "control-plane" или "worker" -- используется Ansible-инвентарём позже
    vcpu    = number
    memory  = number # в мегабайтах
    disk_gb = number
    ip      = string # без маски -- маска задаётся отдельно ниже
  }))
  default = [
    {
      name    = "k8s-control-plane"
      role    = "control-plane"
      vcpu    = 2
      memory  = 4096
      disk_gb = 20
      ip      = "192.168.50.180"
    },
    {
      name    = "k8s-worker-1"
      role    = "worker"
      vcpu    = 4
      memory  = 5120
      disk_gb = 25
      ip      = "192.168.50.181"
    },
    {
      name    = "k8s-worker-2"
      role    = "worker"
      vcpu    = 4
      memory  = 5120
      disk_gb = 25
      ip      = "192.168.50.182"
    },
  ]
}
