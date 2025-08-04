locals {
  name_prefix = "${var.general_configs.env}-${var.general_configs.client}"
  name_suffix = var.general_configs.index != "" ? "-${var.general_configs.index}" : ""
}