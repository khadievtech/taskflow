# providers.tf -- какие провайдеры (плагины Terraform) нужны и откуда их брать.
#
# bpg/proxmox -- актуальный, активно поддерживаемый провайдер для Proxmox
# (проверено поиском: "де-факто стандарт" на 2026 год). Старый
# Telmate/proxmox в основном не поддерживается -- сознательно не используем.

terraform {
  required_version = ">= 1.9"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.113"  # актуальная на момент установки (сентябрь 2026) -- см. https://github.com/bpg/terraform-provider-proxmox/releases
    }
  }
}

provider "proxmox" {
  # endpoint и api_token НЕ хардкожены здесь -- берутся из переменных,
  # значения которых заданы в terraform.tfvars (тот файл в .gitignore,
  # тот же паттерн разделения "публичный/секретный", что использовался
  # для пароля Grafana и токена Telegram-бота на протяжении всего проекта).
  endpoint = var.proxmox_endpoint
  api_token = var.proxmox_api_token

  # Самоподписанный TLS-сертификат Proxmox (веб-интерфейс на 8006 по
  # умолчанию использует именно такой) -- без этой строки Terraform
  # откажется подключаться, посчитав сертификат недоверенным.
  insecure = true
}
