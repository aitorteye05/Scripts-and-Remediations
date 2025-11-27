<# 
.SYNOPSIS
    Detecta si el servicio RpcLocator está habilitado o en ejecución.
.DESCRIPTION
    Devuelve exit 1 si el servicio está en estado 'Running' o su tipo de inicio no es 'Disabled'.
#>

$service = Get-Service -Name RpcLocator -ErrorAction SilentlyContinue

if ($null -eq $service) {
    Write-Output "El servicio RpcLocator no está presente en el sistema."
    exit 0
}

if ($service.Status -eq 'Running') {
    Write-Output "El servicio RpcLocator está en ejecución."
    exit 1
}

# Verificar tipo de inicio
$startMode = (Get-WmiObject -Class Win32_Service -Filter "Name='RpcLocator'").StartMode

if ($startMode -ne 'Disabled') {
    Write-Output "El servicio RpcLocator está configurado como '$startMode'."
    exit 1
}

Write-Output "El servicio RpcLocator está deshabilitado y no se está ejecutando."
exit 0
