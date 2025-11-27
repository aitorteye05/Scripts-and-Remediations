<# 
.SYNOPSIS
    Detecta si NetBIOS está habilitado en interfaces de red conectadas a redes públicas.
.DESCRIPTION
    Este script revisa todas las interfaces de red conectadas a redes con perfil "Public".
    Si alguna tiene NetBIOS activado (NetbiosOptions ≠ 2), devuelve código de salida 1.
#>

# Obtener todas las interfaces con red tipo "Public"
$publicProfiles = Get-NetConnectionProfile | Where-Object {$_.NetworkCategory -eq "Public"}

$nonCompliant = $false

foreach ($profile in $publicProfiles) {
    $alias = $profile.InterfaceAlias
    $adapter = Get-NetAdapter | Where-Object { $_.InterfaceAlias -eq $alias }

    if ($adapter) {
        $index = $adapter.ifIndex
        $regPath = "HKLM:\SYSTEM\CurrentControlSet\Services\NetBT\Parameters\Interfaces\Tcpip_$index"

        if (Test-Path $regPath) {
            $netbios = Get-ItemProperty -Path $regPath -Name NetbiosOptions -ErrorAction SilentlyContinue

            if ($null -ne $netbios -and $netbios.NetbiosOptions -ne 2) {
                Write-Output "NetBIOS está habilitado en interfaz pública: $alias (NetbiosOptions=$($netbios.NetbiosOptions))"
                $nonCompliant = $true
            }
        }
    }
}

if ($nonCompliant) {
    exit 1  # No cumple
} else {
    Write-Output "NetBIOS está correctamente deshabilitado en todas las interfaces públicas."
    exit 0  # Cumple
}
