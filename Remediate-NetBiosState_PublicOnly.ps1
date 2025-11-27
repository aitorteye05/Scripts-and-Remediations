<#
.SYNOPSIS
    Desactiva NetBIOS sobre TCP/IP solo en interfaces conectadas a redes de tipo "Public".
.DESCRIPTION
    Cambia el valor de NetbiosOptions a 2 (deshabilitado) en las interfaces de red con perfil "Public".
#>

# Obtener todas las interfaces de red con perfil público
$publicProfiles = Get-NetConnectionProfile | Where-Object {$_.NetworkCategory -eq "Public"}

foreach ($profile in $publicProfiles) {
    $alias = $profile.InterfaceAlias
    $adapter = Get-NetAdapter | Where-Object { $_.InterfaceAlias -eq $alias }

    if ($adapter) {
        $index = $adapter.ifIndex
        $regPath = "HKLM:\SYSTEM\CurrentControlSet\Services\NetBT\Parameters\Interfaces\Tcpip_$index"

        if (Test-Path $regPath) {
            $currentValue = (Get-ItemProperty -Path $regPath -Name NetbiosOptions -ErrorAction SilentlyContinue).NetbiosOptions

            if ($currentValue -ne 2) {
                Set-ItemProperty -Path $regPath -Name NetbiosOptions -Value 2
                Write-Output "NetBIOS deshabilitado en interfaz pública: $alias"
            } else {
                Write-Output "NetBIOS ya está deshabilitado en: $alias"
            }
        }
    }
}
