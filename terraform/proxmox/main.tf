# main.tf -- описание самих виртуальных машин.
#
# for_each по var.nodes, а не три отдельных блока resource -- тот же
# принцип, что и count в Kubernetes Deployment: добавить четвёртый узел
# означает добавить один элемент в список в variables.tf, а не копировать
# и множить блоки кода здесь.

resource "proxmox_virtual_environment_vm" "node" {
  for_each = { for n in var.nodes : n.name => n }

  name      = each.value.name
  node_name = var.proxmox_node

  clone {
    vm_id = 9000 # ID шаблона, который мы создали вручную в Proxmox
    full  = true # полный, независимый клон -- НЕ linked clone. Linked
    # clone экономит место на диске, но остаётся зависимым от шаблона:
    # удаление или повреждение шаблона сломает все клоны разом. Full clone
    # дороже по месту, но каждая VM полностью автономна после создания.
  }

  cpu {
    cores = each.value.vcpu
  }

  memory {
    dedicated = each.value.memory
  }

  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    size         = each.value.disk_gb
  }

  network_device {
    bridge = var.network_bridge
  }

  # Cloud-init: сюда попадают SSH-ключ и сетевые настройки, которые
  # применятся ПРИ ПЕРВОЙ ЗАГРУЗКЕ каждого клона -- ровно то, ради чего
  # мы создавали шаблон именно с cloud-init диском (qm set --ide2 ...).
  initialization {
    ip_config {
      ipv4 {
        address = "${each.value.ip}/24"
        gateway = var.network_gateway
      }
    }

    user_account {
      keys = [var.ssh_public_key]
      # username по умолчанию для облачных образов Ubuntu -- "ubuntu".
      # Не переопределяем осознанно: это стандартное, ожидаемое имя,
      # которое Ansible будет использовать для подключения по SSH.
    }
  }

  agent {
    # QEMU guest agent -- позволяет Proxmox и Terraform узнавать реальный
    # IP-адрес VM и корректно дожидаться её полной готовности, а не только
    # факта запуска процесса. Без агента Terraform иногда считает VM
    # готовой раньше, чем внутри неё реально поднялась сеть.
    enabled = true
  }

  # Ожидание готовности агента -- та же идея, что startupProbe в наших
  # Kubernetes-манифестах backend: не считать ресурс готовым по факту
  # запуска процесса, а дождаться реального подтверждения изнутри.
  started = true
}

output "node_ips" {
  description = "IP-адреса созданных узлов -- пригодятся для инвентаря Ansible"
  value = {
    for name, vm in proxmox_virtual_environment_vm.node : name => [
      for n in var.nodes : n.ip if n.name == name
    ][0]
  }
}
