<# 
.SYNOPSIS
    Deshabilita y detiene el servicio RpcLocator si está habilitado o en ejecución.
#>

$service = Get-Service -Name RpcLocator -ErrorAction SilentlyContinue

if ($null -ne $service) {
    if ($service.Status -eq 'Running') {
        Stop-Service -Name RpcLocator -Force
    }

    Set-Service -Name RpcLocator -StartupType Disabled
    Write-Output "El servicio RpcLocator ha sido deshabilitado y detenido."
} else {
    Write-Output "El servicio RpcLocator no está presente en el sistema."
}
