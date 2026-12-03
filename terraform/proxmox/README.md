# Terraform: виртуальные машины для Kubernetes-кластера на Proxmox

Создаёт три VM (клоны cloud-init шаблона `ubuntu-24-04-template`,
подготовленного вручную -- см. `docs/proxmox-template-setup.md`)
для будущего kubeadm-кластера: один control-plane и два worker.

## Предпосылки (уже выполнены вручную в Proxmox)

- Пользователь `terraform@pve` и API-токен с ролью `PVEVMAdmin` на `/`
- Cloud-init шаблон `ubuntu-24-04-template` (VM ID 9000)
- Сетевой мост `vmbr0`, подсеть `192.168.50.0/24`

## Установка

```bash
cd terraform/proxmox
cp terraform.tfvars.example terraform.tfvars
# отредактировать terraform.tfvars -- вписать реальный токен и SSH-ключ

terraform init
terraform plan    # посмотреть, что будет создано, ничего не применяя
terraform apply   # реально создать три VM
```

## Что дальше

`terraform apply` создаёт только сами VM -- голые Ubuntu-серверы,
доступные по SSH, без единого компонента Kubernetes внутри. Следующий
шаг -- Ansible-плейбук, который настраивает ОС и разворачивает
kubeadm-кластер поверх этих трёх машин.

## Удаление

```bash
terraform destroy
```

Полностью уничтожает все три VM. Полезно для пересборки с нуля, если
что-то пошло не так на раннем этапе.
