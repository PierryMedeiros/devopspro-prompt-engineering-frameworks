variable "bucket_name" {
  description = "Nome lógico do bucket (sem prefixo hvt- nem sufixo de ambiente; o módulo monta o nome final como hvt-<bucket_name>-<environment>)."
  type        = string
}

variable "environment" {
  description = "Nome do ambiente (dev, staging, production)."
  type        = string
}

variable "owner" {
  description = "Time/squad responsável pelo bucket. Vai como tag Owner."
  type        = string
}

variable "cost_center" {
  description = "Centro de custo do squad consumidor. Vai como tag CostCenter."
  type        = string
}

variable "tags" {
  description = "Tags adicionais a fundir com as tags obrigatórias (Owner, CostCenter, Environment, Name)."
  type        = map(string)
  default     = {}
}

variable "kms_key_arn" {
  description = "ARN da chave KMS para SSE-KMS. Se null, o bucket usa SSE-S3 (AES256)."
  type        = string
  default     = null
}

variable "logging_target_bucket" {
  description = "Bucket destino dos access logs. Se null ou vazio, o logging não é configurado."
  type        = string
  default     = null
}
