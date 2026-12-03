# user_data de cada instancia. templatefile() sustituye las ${...} del script por estos valores.
locals {
  bastion_user_data = templatefile("${path.module}/user_data/bastion.sh", {
    hostname = "bastion"
  })

  payment_user_data = templatefile("${path.module}/user_data/payment.sh", {
    hostname = "payment"
    repo_url = var.repo_url
  })
}
