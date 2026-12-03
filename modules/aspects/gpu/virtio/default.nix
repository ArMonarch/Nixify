###################################################
# virtio-gpu guest graphics for NixOS (UTM's QEMU backend): accelerated
# OpenGL through Mesa's virgl driver, with the VM's display set to
# virtio-gpu-gl-pci ("GPU Supported"); Vulkan via lavapipe (software)
###################################################
{
  hardware.graphics.enable = true;
}
