# AD Red Team Lab - Vagrantfile
# Requires: VirtualBox + Vagrant (vagrant plugin install vagrant-vbguest is optional)
#
# Boxes used (Vagrant Cloud, community-maintained eval images):
#   gusztavvargadr/windows-server   -> Windows Server 2022 Eval
#   gusztavvargadr/windows-10       -> Windows 10 Eval
# Swap these for your own Packer-built boxes if you prefer official media.
#
# Network: host-only 192.168.56.0/24 (VirtualBox default) — NOT bridged to
# your real LAN. Keep it that way; this domain has deliberately weak creds.

ENV["VAGRANT_NO_PARALLEL"] = "yes"

Vagrant.configure("2") do |config|
  config.vm.box_check_update = false
  config.vm.boot_timeout = 600

  # ---------------------------------------------------------------- DC01 ---
  config.vm.define "DC01" do |dc|
    dc.vm.box = "gusztavvargadr/windows-server"
    dc.vm.hostname = "DC01"
    dc.vm.network "private_network", ip: "192.168.56.10"
    dc.vm.provider "virtualbox" do |vb|
      vb.name = "AD-Lab-DC01"
      vb.memory = 4096
      vb.cpus = 2
    end
    dc.vm.provision "shell", path: "scripts/dc-promote.ps1"
    # Reboot after promotion, then run the AD object + vuln-config scripts
    dc.vm.provision "reload"
    dc.vm.provision "shell", path: "scripts/create-ad-objects.ps1"
    dc.vm.provision "shell", path: "scripts/vulnerable-config.ps1"
  end

  # --------------------------------------------------------------- SRV01 ---
  config.vm.define "SRV01" do |srv|
    srv.vm.box = "gusztavvargadr/windows-server"
    srv.vm.hostname = "SRV01"
    srv.vm.network "private_network", ip: "192.168.56.11"
    srv.vm.provider "virtualbox" do |vb|
      vb.name = "AD-Lab-SRV01"
      vb.memory = 2048
      vb.cpus = 2
    end
    srv.vm.provision "shell", path: "scripts/member-join.ps1", args: ["192.168.56.10"]
  end

  # ---------------------------------------------------------------- WS01 ---
  config.vm.define "WS01" do |ws|
    ws.vm.box = "gusztavvargadr/windows-10"
    ws.vm.hostname = "WS01"
    ws.vm.network "private_network", ip: "192.168.56.12"
    ws.vm.provider "virtualbox" do |vb|
      vb.name = "AD-Lab-WS01"
      vb.memory = 2048
      vb.cpus = 2
    end
    ws.vm.provision "shell", path: "scripts/member-join.ps1", args: ["192.168.56.10"]
  end
end
