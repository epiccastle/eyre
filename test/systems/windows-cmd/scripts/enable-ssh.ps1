# Install OpenSSH Server capability
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0

# Start sshd and set to auto-start on boot
Start-Service sshd
Set-Service -Name sshd -StartupType 'Automatic'

# Firewall rule (often auto-created by the capability, but ensure it exists)
if (!(Get-NetFirewallRule -Name "OpenSSH-Server-In-TCP" -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -DisplayName 'OpenSSH Server (sshd)' `
        -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22
}

# Keep cmd.exe as the default shell for SSH sessions (do not set DefaultShell)
#OpenSSH default is cmd.exe when HKLM:\SOFTWARE\OpenSSH\DefaultShell is unset
if (Get-ItemProperty -Path "HKLM:\SOFTWARE\OpenSSH" -Name DefaultShell -ErrorAction SilentlyContinue) {
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\OpenSSH" -Name DefaultShell -Force
}

# Mark first-logon setup complete so Packer's WinRM provisioner can take over
New-Item -Path C:\ -Name "ssh-ready.flag" -ItemType File -Force