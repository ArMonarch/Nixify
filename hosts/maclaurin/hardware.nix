{ modulesPath, ... }:
{
  # UTM's QEMU backend on Apple Silicon: virtio disk, network and gpu (the
  # profile puts their drivers in the initrd), plus NVMe and xHCI USB in case
  # the VM's drive or input is set to those instead.
  imports = [ (modulesPath + "/profiles/qemu-guest.nix") ];

  # UTM's firmware names the serial port as the console (ACPI SPCR), so the
  # kernel prints only there, fbcon never takes over the screen (it waits for
  # text on a VT), and the display stays blank. The last console= is
  # /dev/console: the screen, with serial kept as a second one.
  boot.kernelParams = [
    "console=ttyAMA0"
    "console=tty1"
  ];

  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "nvme"
    "usbhid"
    "usb_storage"
    "sr_mod"
  ];
}
