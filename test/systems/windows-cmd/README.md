Windows system (cmd.exe default shell)
======================================

Identical to `../windows` (Windows Server 2022 Server Core, en-US, x64, qemu
disk image built with hashicorp Packer) with one difference: the OpenSSH
server's default shell is left as **cmd.exe** instead of PowerShell.

- `http/autounattend.xml` sets `HKLM:\SOFTWARE\OpenSSH\DefaultShell` to
  `C:\Windows\System32\cmd.exe`.
- `scripts/enable-ssh.ps1` removes any `DefaultShell` value so cmd.exe is used.
- The running machine forwards guest port 22 to host port **22006**
  (`:windows-cmd` in `test/spire_test/config.clj`) and uses VNC display `:2`.
- `iso` is a symlink to `../windows/iso` so the already-downloaded ISO is
  reused instead of downloading another 5GB copy.

Spire handles both default shells: it invokes `powershell.exe` explicitly
(see `src/clj/spire/utils/windows.clj`), so the tests should behave the same
on `:windows` and `:windows-cmd`.

Building
========

```shell
make
```

Make sure packer and qemu are installed. If the iso download 404s, get a fresh
one:

Open https://www.microsoft.com/en-us/evalcenter/evaluate-windows-server-2022 in a browser, start
the download, copy the resulting .iso URL from the download manager / Network tab, and paste it into
the Makefile.

packer will print out details. You can watch the machine build with vnc:

```shell
vncviewer localhost:5972
```

the vnc port is different every run.

Running
=======

```shell
make run    # starts the vm in the background, ssh on localhost:22006
make kill   # stops it
```

Files
=====

http/autounattend.xml
---------------------
Unattended install + first-boot SSH setup. Same as `../windows/autounattend.xml`
except FirstLogonCommand 4 sets the default SSH shell to `cmd.exe`.

scripts/enable-ssh.ps1
----------------------
installs and starts sshd, opens firewall, ensures DefaultShell is unset

scripts/shrink-image.ps1
------------------------
minimize disk footprint before export

windows-server-cmd.pkr.hcl
--------------------------
the Packer template
